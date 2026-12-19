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
      'v2 .rsbk round-trip preserves all 5 Schema v7 fields across LWW smart merge',
      () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final lentAt = now - 86400000;

    await db.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'v7-book-1',
        title: 'Words of Radiance',
        authors: jsonEncode(['Brandon Sanderson']),
        format: const Value('audiobook'),
        status: 'lent',
        lastReadPage: const Value(4),
        lastReadParagraphIndex: const Value(19),
        totalDurationMinutes: const Value(2880),
        listenedDurationMinutes: const Value(1440),
        lentAt: Value(lentAt),
        remindAfterDays: const Value(21),
        spineColorHex: 0xFF123456,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now,
        updatedAt: now + 1000,
      ),
    );

    final bytes = await serializer.serializeDatabase(db);
    final snapshot = await deserializer.deserializeBytes(bytes);
    expect(snapshot.schemaVersion, BackupSerializer.currentSchemaVersion);

    // Restore into a fresh DB containing an older version of the same book
    final targetDb = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => targetDb.close());
    await targetDb.customSelect('SELECT 1').get();

    await targetDb.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'v7-book-1',
        title: 'Words of Radiance',
        authors: jsonEncode(['Brandon Sanderson']),
        status: 'tbr',
        spineColorHex: 0xFF123456,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now,
        updatedAt: now, // older than backup's now + 1000
      ),
    );

    final result = await restoreService.restoreSnapshot(
      targetDb,
      snapshot,
      mode: RestoreMode.smartMerge,
    );
    expect(result.success, isTrue);

    final restored = await targetDb.bookDao.getBookById('v7-book-1');
    expect(restored, isNotNull);
    expect(restored!.lastReadParagraphIndex, 19);
    expect(restored.totalDurationMinutes, 2880);
    expect(restored.listenedDurationMinutes, 1440);
    expect(restored.lentAt, lentAt);
    expect(restored.remindAfterDays, 21);
  });

  test(
      'fixture v1 .rsbk imports cleanly with all 5 Schema v7 columns defaulted to null',
      () async {
    final v1Fixture = {
      'schema_version': 1,
      'app_version': '1.1.0',
      'exported_at': 1700000000000,
      'device_id': 'legacy-device',
      'data': {
        'books': [
          {
            'id': 'legacy-book-1',
            'isbn13': '9780441172719',
            'title': 'Dune',
            'authors': jsonEncode(['Frank Herbert']),
            'page_count': 658,
            'format': 'paperback',
            'status': 'finished',
            'last_read_page': 658,
            'spine_color_hex': 0xFFE0A96D,
            'spine_text_hex': 0xFF000000,
            'created_at': 1700000000000,
            'updated_at': 1700000000000,
          }
        ],
        'shelves': [],
        'shelf_items': [],
        'book_shelves': [],
        'reading_sessions': [],
        'book_notes': [],
      },
    };

    final gzipped = gzip.encode(utf8.encode(jsonEncode(v1Fixture)));
    final snapshot = await deserializer.deserializeBytes(gzipped);
    expect(snapshot.schemaVersion, 1);

    final result = await restoreService.restoreSnapshot(db, snapshot);
    expect(result.success, isTrue);
    expect(result.booksMerged, 1);

    final book = await db.bookDao.getBookById('legacy-book-1');
    expect(book, isNotNull);
    expect(book!.title, 'Dune');
    expect(book.lastReadParagraphIndex, isNull);
    expect(book.totalDurationMinutes, isNull);
    expect(book.listenedDurationMinutes, isNull);
    expect(book.lentAt, isNull);
    expect(book.remindAfterDays, isNull);
  });
}
