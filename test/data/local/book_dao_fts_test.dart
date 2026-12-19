import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';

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
      'rebuildFtsIndex restores deleted books_fts rows so watchSearchBooksFts matches again',
      () async {
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'fts-book-1',
        title: 'The Left Hand of Darkness',
        authors: jsonEncode(['Ursula K. Le Guin']),
        status: 'finished',
        description:
            const Value('Envoy Genly Ai visits the winter world of Gethen.'),
        spineColorHex: 0xFF1E3A8A,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await db.bookDao.insertBookNote(
      BookNotesCompanion.insert(
        id: 'fts-note-1',
        bookId: 'fts-book-1',
        noteType: 'quote',
        content:
            'Light is the left hand of darkness and darkness the right hand of light.',
        createdAt: now,
      ),
    );

    // Confirm initial match works
    final beforeDelete = await db.bookDao.watchSearchBooksFts('Gethen').first;
    expect(beforeDelete.map((b) => b.id), ['fts-book-1']);

    // Manually corrupt/delete rows from books_fts
    await db.customStatement('DELETE FROM books_fts;');
    final afterDelete = await db.bookDao.searchBooksFts('Gethen');
    expect(afterDelete, isEmpty);

    // Rebuild index and verify both book and note matches return
    await db.bookDao.rebuildFtsIndex();

    final rebuiltBookMatch =
        await db.bookDao.watchSearchBooksFts('Gethen').first;
    expect(rebuiltBookMatch.map((b) => b.id), ['fts-book-1']);

    final rebuiltNoteMatch =
        await db.bookDao.watchSearchBooksFts('darkness').first;
    expect(rebuiltNoteMatch.map((b) => b.id), ['fts-book-1']);
  });
}
