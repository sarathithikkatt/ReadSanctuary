import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/backup/backup_deserializer.dart';
import 'package:readsanctuary/data/backup/backup_serializer.dart';
import 'package:readsanctuary/data/backup/restore_backup_service.dart';
import 'package:readsanctuary/data/local/database.dart';

void main() {
  late AppDatabase db;
  late BackupSerializer serializer;
  late BackupDeserializer deserializer;
  late RestoreBackupService restoreService;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    serializer = BackupSerializer();
    deserializer = BackupDeserializer();
    restoreService = RestoreBackupService();
    await db.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await db.close();
  });

  test(
      'v3 .rsbk round-trip preserves audioPath, highlight metadata, and read_cycles idempotently',
      () async {
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'v8-book-1',
        title: 'Project Hail Mary',
        authors: jsonEncode(['Andy Weir']),
        format: const Value('audiobook'),
        status: 'finished',
        audioPath: const Value('audiobooks/v8-book-1.m4b'),
        finishedAt: Value(now - 100000),
        spineColorHex: 0xFF123456,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now - 200000,
        updatedAt: now,
      ),
    );

    await db.bookDao.insertBookNote(
      BookNotesCompanion.insert(
        id: 'v8-note-1',
        bookId: 'v8-book-1',
        noteType: 'quote',
        content: 'Amaze! Amaze!',
        pageNumber: const Value(4),
        paragraphIndex: const Value(2),
        highlightColor: const Value('mint'),
        annotation: const Value('Favorite Rocky quote'),
        createdAt: now - 50000,
      ),
    );

    await db.sessionDao.insertReadCycle(
      ReadCyclesCompanion.insert(
        id: 'v8-cycle-1',
        bookId: 'v8-book-1',
        cycleNumber: const Value(1),
        finishedAt: Value(now - 100000),
        rating: const Value(5.0),
        notes: const Value('First listen'),
        createdAt: now - 100000,
      ),
    );
    await db.sessionDao.insertReadCycle(
      ReadCyclesCompanion.insert(
        id: 'v8-cycle-2',
        bookId: 'v8-book-1',
        cycleNumber: const Value(2),
        finishedAt: Value(now),
        rating: const Value(5.0),
        notes: const Value('Reread on road trip'),
        createdAt: now,
      ),
    );

    final bytes = await serializer.serializeDatabase(db);
    final snapshot = await deserializer.deserializeBytes(bytes);
    expect(snapshot.schemaVersion, BackupSerializer.currentSchemaVersion);
    expect(snapshot.readCycles.length, 2);

    final targetDb = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => targetDb.close());
    await targetDb.customSelect('SELECT 1').get();

    final r1 = await restoreService.restoreSnapshot(targetDb, snapshot);
    final r2 = await restoreService.restoreSnapshot(targetDb, snapshot);
    expect(r1.success, isTrue);
    expect(r1.readCyclesMerged, 2);
    expect(r2.readCyclesMerged, 0);

    final restoredBook = await targetDb.bookDao.getBookById('v8-book-1');
    expect(restoredBook?.audioPath, 'audiobooks/v8-book-1.m4b');

    final restoredNotes =
        await targetDb.sessionDao.getNotesForBook('v8-book-1');
    expect(restoredNotes.single.paragraphIndex, 2);
    expect(restoredNotes.single.highlightColor, 'mint');
    expect(restoredNotes.single.annotation, 'Favorite Rocky quote');

    final restoredCycles =
        await targetDb.sessionDao.getReadCyclesForBook('v8-book-1');
    expect(restoredCycles.length, 2);
    expect(restoredCycles.last.notes, 'Reread on road trip');
  });

  test(
      'fixture v2 .rsbk imports cleanly into v8 schema with empty readCycles and null highlight fields',
      () async {
    final v2Fixture = {
      'schema_version': 2,
      'app_version': '1.2.0',
      'exported_at': 1700000000000,
      'device_id': 'v2-device',
      'data': {
        'books': [
          {
            'id': 'v2-book-1',
            'title': 'The Hobbit',
            'authors': jsonEncode(['J.R.R. Tolkien']),
            'page_count': 310,
            'format': 'paperback',
            'status': 'finished',
            'last_read_page': 310,
            'last_read_paragraph_index': 5,
            'spine_color_hex': 0xFF1F4E5F,
            'spine_text_hex': 0xFFFFFFFF,
            'created_at': 1700000000000,
            'updated_at': 1700000000000,
          }
        ],
        'shelves': [],
        'shelf_items': [],
        'book_shelves': [],
        'reading_sessions': [],
        'book_notes': [
          {
            'id': 'v2-note-1',
            'book_id': 'v2-book-1',
            'note_type': 'quote',
            'content': 'In a hole in the ground there lived a hobbit.',
            'page_number': 1,
            'created_at': 1700000000000,
          }
        ],
      },
    };

    final gz = gzip.encode(utf8.encode(jsonEncode(v2Fixture)));
    final snapshot = await deserializer.deserializeBytes(gz);
    expect(snapshot.schemaVersion, 2);
    expect(snapshot.readCycles, isEmpty);

    final res = await restoreService.restoreSnapshot(db, snapshot);
    expect(res.success, isTrue);
    expect(res.booksMerged, 1);
    expect(res.notesMerged, 1);

    final book = await db.bookDao.getBookById('v2-book-1');
    expect(book?.audioPath, isNull);
    final note = (await db.sessionDao.getNotesForBook('v2-book-1')).single;
    expect(note.highlightColor, isNull);
    expect(note.paragraphIndex, isNull);
  });
}
