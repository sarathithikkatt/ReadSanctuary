import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/backup/backup_deserializer.dart';
import 'package:readsanctuary/data/backup/backup_diff_preview.dart';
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
      'v4 .rsbk round-trip preserves reading_challenges and computes interactive diff preview & per-book decisions',
      () async {
    final now = DateTime.now().millisecondsSinceEpoch;

    // Book 1 in incoming snapshot (newer status + page than target)
    await db.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'b-shared',
        title: 'Mistborn',
        authors: jsonEncode(['Brandon Sanderson']),
        status: 'finished',
        lastReadPage: const Value(541),
        spineColorHex: 0xFF123456,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now - 100000,
        updatedAt: now + 5000,
      ),
    );

    // Book 2 in incoming snapshot (older timestamp than target, but user can choose useBackup)
    await db.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'b-conflict',
        title: 'Dune',
        authors: jsonEncode(['Frank Herbert']),
        status: 'reading',
        lastReadPage: const Value(120),
        spineColorHex: 0xFF654321,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now - 100000,
        updatedAt: now - 5000,
      ),
    );

    await db.sessionDao.upsertReadingChallenge(
      ReadingChallengesCompanion.insert(
        id: 'chal-1',
        title: 'Cosmere Marathon',
        metricType: const Value('pages'),
        targetValue: 3000,
        startDateMs: now - 500000,
        endDateMs: now + 5000000,
        createdAt: now - 10000,
        updatedAt: now,
      ),
    );

    final bytes = await serializer.serializeDatabase(db);
    final snapshot = await deserializer.deserializeBytes(bytes);
    expect(snapshot.schemaVersion, 4);
    expect(snapshot.readingChallenges.length, 1);

    final targetDb = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => targetDb.close());
    await targetDb.customSelect('SELECT 1').get();

    // Local DB has older b-shared and NEWER b-conflict
    await targetDb.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'b-shared',
        title: 'Mistborn',
        authors: jsonEncode(['Brandon Sanderson']),
        status: 'reading',
        lastReadPage: const Value(200),
        spineColorHex: 0xFF123456,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now - 100000,
        updatedAt: now,
      ),
    );
    await targetDb.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'b-conflict',
        title: 'Dune',
        authors: jsonEncode(['Frank Herbert']),
        status: 'finished',
        lastReadPage: const Value(412),
        spineColorHex: 0xFF654321,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now - 100000,
        updatedAt: now + 20000, // Local is newer!
      ),
    );

    final preview = await restoreService.computeDiffPreview(targetDb, snapshot);
    expect(preview.bookChanges.length, 2);
    expect(preview.localNewerConflictsCount, 1);
    expect(preview.challengesToAddOrUpdate, 1);

    final duneItem =
        preview.bookChanges.firstWhere((c) => c.decisionKey == 'b-conflict');
    expect(duneItem.isLocalNewer, isTrue);
    expect(duneItem.defaultResolution, ConflictResolution.keepLocal);

    final mistbornItem =
        preview.bookChanges.firstWhere((c) => c.decisionKey == 'b-shared');
    expect(mistbornItem.defaultResolution, ConflictResolution.useBackup);

    // Explicitly override: keepLocal for Mistborn despite older timestamp, useBackup for Dune despite local newer
    final result = await restoreService.restoreSnapshot(
      targetDb,
      snapshot,
      bookDecisions: {
        'b-shared': ConflictResolution.keepLocal,
        'b-conflict': ConflictResolution.useBackup,
      },
    );
    expect(result.success, isTrue);
    expect(result.challengesMerged, 1);

    final finalMistborn = await targetDb.bookDao.getBookById('b-shared');
    final finalDune = await targetDb.bookDao.getBookById('b-conflict');
    expect(finalMistborn!.status, 'reading'); // kept local
    expect(finalDune!.status, 'reading'); // overwritten from backup
    expect(finalDune.lastReadPage, 120);

    final challenges = await targetDb.sessionDao.getAllReadingChallenges();
    expect(challenges.single.title, 'Cosmere Marathon');
    expect(challenges.single.targetValue, 3000);
  });

  test(
      'fixture v3 .rsbk imports cleanly into v9 schema with empty readingChallenges',
      () async {
    final v3Fixture = {
      'schema_version': 3,
      'app_version': '1.3.0',
      'exported_at': 1700000000000,
      'device_id': 'v3-device',
      'data': {
        'books': [
          {
            'id': 'v3-book-1',
            'title': 'The Name of the Wind',
            'authors': jsonEncode(['Patrick Rothfuss']),
            'format': 'paperback',
            'status': 'finished',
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
        'book_notes': [],
        'read_cycles': [],
      },
    };

    final compressed = gzip.encode(utf8.encode(jsonEncode(v3Fixture)));
    final snapshot = await deserializer.deserializeBytes(compressed);
    expect(snapshot.readingChallenges, isEmpty);

    final result = await restoreService.restoreSnapshot(db, snapshot);
    expect(result.success, isTrue);
    expect(result.booksMerged, 1);
    expect(result.challengesMerged, 0);
  });
}
