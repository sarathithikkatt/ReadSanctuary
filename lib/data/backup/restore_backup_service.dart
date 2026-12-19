import 'package:drift/drift.dart';
import '../local/database.dart';
import 'backup_diff_preview.dart';
import 'models/backup_snapshot_dto.dart';

/// Restore operation mode.
enum RestoreMode {
  /// Preserves local data and merges records using Last-Write-Wins (LWW) based on timestamps.
  smartMerge,

  /// Wipes all existing local database tables before writing backup records.
  overwrite,
}

/// Result of a restore operation detailing record counts.
class RestoreResult {
  final bool success;
  final int booksMerged;
  final int shelvesMerged;
  final int sessionsMerged;
  final int notesMerged;
  final int readCyclesMerged;
  final int challengesMerged;
  final String message;

  const RestoreResult({
    required this.success,
    this.booksMerged = 0,
    this.shelvesMerged = 0,
    this.sessionsMerged = 0,
    this.notesMerged = 0,
    this.readCyclesMerged = 0,
    this.challengesMerged = 0,
    required this.message,
  });
}

/// Service that previews diffs and executes atomic database restoration from a BackupSnapshotDto.
class RestoreBackupService {
  /// Computes a non-mutating diff preview comparing [snapshot] against [db].
  Future<BackupDiffPreview> computeDiffPreview(
    AppDatabase db,
    BackupSnapshotDto snapshot,
  ) async {
    final existingShelves = await db.shelfDao.getAllShelves();
    final shelfMap = {for (final s in existingShelves) s.id: s};
    int shelvesToAddOrUpdate = 0;
    for (final raw in snapshot.shelves) {
      final id = raw['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final updatedAt = (raw['updated_at'] as num?)?.toInt() ?? 0;
      final existing = shelfMap[id];
      if (existing == null || updatedAt >= existing.updatedAt) {
        shelvesToAddOrUpdate++;
      }
    }

    final existingBooks = await db.bookDao.getAllBooks(includeDeleted: true);
    final bookIdMap = {for (final b in existingBooks) b.id: b};
    final bookIsbnMap = {
      for (final b in existingBooks)
        if (b.isbn13 != null && b.isbn13!.isNotEmpty) b.isbn13!: b,
    };

    final changes = <BookConflictItem>[];
    int unchangedBooksCount = 0;

    for (final raw in snapshot.books) {
      final id = raw['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final isbn13 = raw['isbn13']?.toString();
      Book? existing = bookIdMap[id];
      if (existing == null && isbn13 != null && isbn13.isNotEmpty) {
        existing = bookIsbnMap[isbn13];
      }

      final incomingUpdatedAt = (raw['updated_at'] as num?)?.toInt() ?? 0;
      final incomingTitle = raw['title']?.toString() ?? 'Untitled';

      if (existing == null) {
        changes.add(
          BookConflictItem(
            decisionKey: id,
            incomingId: id,
            title: incomingTitle,
            isbn13: isbn13,
            localBook: null,
            incomingRaw: raw,
            localUpdatedAt: 0,
            incomingUpdatedAt: incomingUpdatedAt,
            fieldDiffs: [
              BackupFieldDiff(
                fieldLabel: 'Status',
                localValue: 'Not in library',
                incomingValue: raw['status']?.toString() ?? 'tbr',
              ),
            ],
            defaultResolution: ConflictResolution.useBackup,
          ),
        );
        continue;
      }

      final diffs = _computeBookFieldDiffs(existing, raw);
      if (diffs.isEmpty) {
        unchangedBooksCount++;
        continue;
      }

      final defaultRes = incomingUpdatedAt >= existing.updatedAt
          ? ConflictResolution.useBackup
          : ConflictResolution.keepLocal;

      changes.add(
        BookConflictItem(
          decisionKey: existing.id,
          incomingId: id,
          title: incomingTitle,
          isbn13: isbn13 ?? existing.isbn13,
          localBook: existing,
          incomingRaw: raw,
          localUpdatedAt: existing.updatedAt,
          incomingUpdatedAt: incomingUpdatedAt,
          fieldDiffs: diffs,
          defaultResolution: defaultRes,
        ),
      );
    }

    final existingSessions = await db.sessionDao.getAllSessions();
    final sessionIds = existingSessions.map((s) => s.id).toSet();
    final sessionsToAdd = snapshot.readingSessions
        .where((r) =>
            (r['id']?.toString() ?? '').isNotEmpty &&
            !sessionIds.contains(r['id'].toString()))
        .length;

    final existingNotes = await db.select(db.bookNotes).get();
    final noteMap = {for (final n in existingNotes) n.id: n};
    final notesToAdd = snapshot.bookNotes.where((r) {
      final id = r['id']?.toString() ?? '';
      if (id.isEmpty) return false;
      final existing = noteMap[id];
      if (existing == null) return true;
      return (r['highlight_color'] != null &&
              existing.highlightColor == null) ||
          (r['annotation'] != null && existing.annotation == null);
    }).length;

    final existingCycles = await db.sessionDao.getAllReadCycles();
    final cycleIds = existingCycles.map((c) => c.id).toSet();
    final readCyclesToAdd = snapshot.readCycles
        .where((r) =>
            (r['id']?.toString() ?? '').isNotEmpty &&
            !cycleIds.contains(r['id'].toString()))
        .length;

    final existingChallenges =
        await db.sessionDao.getAllReadingChallenges(includeDeleted: true);
    final challengeMap = {for (final c in existingChallenges) c.id: c};
    int challengesToAddOrUpdate = 0;
    for (final raw in snapshot.readingChallenges) {
      final id = raw['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final updatedAt = (raw['updated_at'] as num?)?.toInt() ?? 0;
      final existing = challengeMap[id];
      if (existing == null || updatedAt >= existing.updatedAt) {
        challengesToAddOrUpdate++;
      }
    }

    return BackupDiffPreview(
      schemaVersion: snapshot.schemaVersion,
      appVersion: snapshot.appVersion,
      deviceId: snapshot.deviceId,
      exportedAt: snapshot.exportedAt,
      bookChanges: changes,
      unchangedBooksCount: unchangedBooksCount,
      shelvesToAddOrUpdate: shelvesToAddOrUpdate,
      sessionsToAdd: sessionsToAdd,
      notesToAdd: notesToAdd,
      readCyclesToAdd: readCyclesToAdd,
      challengesToAddOrUpdate: challengesToAddOrUpdate,
    );
  }

  /// Restores a snapshot into [db] inside a single atomic SQLite transaction.
  /// Optional [bookDecisions] overrides LWW resolution per `decisionKey` (`existing.id` or incoming `id`).
  Future<RestoreResult> restoreSnapshot(
    AppDatabase db,
    BackupSnapshotDto snapshot, {
    RestoreMode mode = RestoreMode.smartMerge,
    Map<String, ConflictResolution>? bookDecisions,
  }) async {
    return db.transaction(() async {
      if (mode == RestoreMode.overwrite) {
        // Clear all tables in dependency order
        await db.delete(db.readingChallenges).go();
        await db.delete(db.readCycles).go();
        await db.delete(db.bookNotes).go();
        await db.delete(db.readingSessions).go();
        await db.delete(db.bookShelves).go();
        await db.delete(db.shelfItems).go();
        await db.delete(db.books).go();
        await db.delete(db.shelves).go();
      }

      int booksMerged = 0;
      int shelvesMerged = 0;
      int sessionsMerged = 0;
      int notesMerged = 0;
      int readCyclesMerged = 0;
      int challengesMerged = 0;

      // 1. Restore Shelves
      final existingShelves = await db.shelfDao.getAllShelves();
      final shelfMap = {for (final s in existingShelves) s.id: s};

      for (final raw in snapshot.shelves) {
        final id = raw['id']?.toString() ?? '';
        if (id.isEmpty) continue;

        final updatedAt = (raw['updated_at'] as num?)?.toInt() ?? 0;
        final existing = shelfMap[id];

        final companion = ShelvesCompanion(
          id: Value(id),
          name: Value(raw['name']?.toString() ?? 'Shelf'),
          woodThemeId: Value(raw['wood_theme_id']?.toString() ?? 'oak'),
          wallThemeId: Value(raw['wall_theme_id']?.toString() ?? 'warm_cream'),
          sortOrder: Value((raw['sort_order'] as num?)?.toInt() ?? 0),
          createdAt: Value((raw['created_at'] as num?)?.toInt() ?? 0),
          updatedAt: Value(updatedAt),
          deletedAt: Value((raw['deleted_at'] as num?)?.toInt()),
        );

        if (existing == null) {
          await db.into(db.shelves).insert(companion);
          shelvesMerged++;
        } else if (updatedAt >= existing.updatedAt) {
          await db.update(db.shelves).replace(companion);
          shelvesMerged++;
        }
      }

      // 2. Restore Books (Smart LWW Merge matching by ID or ISBN-13)
      final existingBooks = await db.bookDao.getAllBooks(includeDeleted: true);
      final bookIdMap = {for (final b in existingBooks) b.id: b};
      final bookIsbnMap = {
        for (final b in existingBooks)
          if (b.isbn13 != null && b.isbn13!.isNotEmpty) b.isbn13!: b
      };

      // Maps backup book IDs to existing local book IDs when ISBN-13 deduplication
      // merges a backup book into a differently-IDed local book so child records
      // (shelf items, sessions, notes, read cycles) do not become orphaned.
      final bookIdRemap = <String, String>{};
      String remapBookId(String rawId) => bookIdRemap[rawId] ?? rawId;

      for (final raw in snapshot.books) {
        final id = raw['id']?.toString() ?? '';
        final isbn13 = raw['isbn13']?.toString();
        if (id.isEmpty) continue;

        final updatedAt = (raw['updated_at'] as num?)?.toInt() ?? 0;

        // Check if book exists locally either by ID or ISBN
        Book? existing = bookIdMap[id];
        if (existing == null && isbn13 != null && isbn13.isNotEmpty) {
          existing = bookIsbnMap[isbn13];
        }
        if (existing != null && existing.id != id) {
          bookIdRemap[id] = existing.id;
        }

        final decisionKey = existing?.id ?? id;
        final explicitDecision =
            bookDecisions?[decisionKey] ?? bookDecisions?[id];
        final companion = _bookCompanionFromRaw(
          raw,
          targetId: existing?.id ?? id,
          updatedAt: updatedAt,
        );

        if (explicitDecision == ConflictResolution.keepLocal) {
          continue;
        }

        if (existing == null) {
          await db.into(db.books).insert(companion);
          booksMerged++;
        } else if (explicitDecision == ConflictResolution.useBackup ||
            updatedAt >= existing.updatedAt) {
          // Explicit choice or Last-Write-Wins
          await db.update(db.books).replace(companion);
          booksMerged++;
        }
      }

      // 3. Restore ShelfItems
      final existingItems = await db.select(db.shelfItems).get();
      final itemMap = {for (final i in existingItems) i.id: i};

      for (final raw in snapshot.shelfItems) {
        final id = raw['id']?.toString() ?? '';
        if (id.isEmpty) continue;

        if (!itemMap.containsKey(id)) {
          final rawBookId = raw['book_id']?.toString();
          final companion = ShelfItemsCompanion(
            id: Value(id),
            shelfId: Value(raw['shelf_id']?.toString() ?? ''),
            itemType: Value(raw['item_type']?.toString() ?? 'book'),
            bookId: Value(
              rawBookId != null && rawBookId.isNotEmpty
                  ? remapBookId(rawBookId)
                  : rawBookId,
            ),
            propAssetId: Value(raw['prop_asset_id']?.toString()),
            displayMode: Value(raw['display_mode']?.toString() ?? 'spine'),
            positionIndex: Value((raw['position_index'] as num?)?.toInt() ?? 0),
          );
          await db.into(db.shelfItems).insert(companion);
        }
      }

      // 4. Restore BookShelves (Many-to-many junction)
      for (final raw in snapshot.bookShelves) {
        final rawBookId = raw['book_id']?.toString() ?? '';
        final bookId = rawBookId.isNotEmpty ? remapBookId(rawBookId) : '';
        final shelfId = raw['shelf_id']?.toString() ?? '';
        if (bookId.isNotEmpty && shelfId.isNotEmpty) {
          await db.into(db.bookShelves).insert(
                BookShelvesCompanion(
                  bookId: Value(bookId),
                  shelfId: Value(shelfId),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }

      // 5. Restore ReadingSessions
      final existingSessions = await db.sessionDao.getAllSessions();
      final sessionMap = {for (final s in existingSessions) s.id: s};

      for (final raw in snapshot.readingSessions) {
        final id = raw['id']?.toString() ?? '';
        if (id.isNotEmpty && !sessionMap.containsKey(id)) {
          final companion = ReadingSessionsCompanion(
            id: Value(id),
            bookId: Value(remapBookId(raw['book_id']?.toString() ?? '')),
            startTime: Value((raw['start_time'] as num?)?.toInt() ?? 0),
            durationSeconds:
                Value((raw['duration_seconds'] as num?)?.toInt() ?? 0),
            startPage: Value((raw['start_page'] as num?)?.toInt() ?? 0),
            endPage: Value((raw['end_page'] as num?)?.toInt() ?? 0),
          );
          await db.into(db.readingSessions).insert(companion);
          sessionsMerged++;
        }
      }

      // 6. Restore BookNotes
      final existingNotes = await db.select(db.bookNotes).get();
      final noteMap = {for (final n in existingNotes) n.id: n};

      for (final raw in snapshot.bookNotes) {
        final id = raw['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final existing = noteMap[id];
        final paragraphIndex = (raw['paragraph_index'] as num?)?.toInt();
        final highlightColor = raw['highlight_color']?.toString();
        final annotation = raw['annotation']?.toString();

        if (existing == null) {
          final companion = BookNotesCompanion(
            id: Value(id),
            bookId: Value(remapBookId(raw['book_id']?.toString() ?? '')),
            noteType: Value(raw['note_type']?.toString() ?? 'thought'),
            content: Value(raw['content']?.toString() ?? ''),
            pageNumber: Value((raw['page_number'] as num?)?.toInt()),
            paragraphIndex: Value(paragraphIndex),
            highlightColor: Value(highlightColor),
            annotation: Value(annotation),
            createdAt: Value((raw['created_at'] as num?)?.toInt() ?? 0),
          );
          await db.into(db.bookNotes).insert(companion);
          notesMerged++;
        } else if ((highlightColor != null &&
                existing.highlightColor == null) ||
            (annotation != null && existing.annotation == null)) {
          await (db.update(db.bookNotes)..where((t) => t.id.equals(id))).write(
            BookNotesCompanion(
              paragraphIndex: Value(existing.paragraphIndex ?? paragraphIndex),
              highlightColor: Value(existing.highlightColor ?? highlightColor),
              annotation: Value(existing.annotation ?? annotation),
            ),
          );
          notesMerged++;
        }
      }

      // 7. Restore ReadCycles
      final existingCycles = await db.sessionDao.getAllReadCycles();
      final cycleMap = {for (final c in existingCycles) c.id: c};

      for (final raw in snapshot.readCycles) {
        final id = raw['id']?.toString() ?? '';
        if (id.isNotEmpty && !cycleMap.containsKey(id)) {
          final companion = ReadCyclesCompanion(
            id: Value(id),
            bookId: Value(remapBookId(raw['book_id']?.toString() ?? '')),
            cycleNumber: Value((raw['cycle_number'] as num?)?.toInt() ?? 1),
            startedAt: Value((raw['started_at'] as num?)?.toInt()),
            finishedAt: Value((raw['finished_at'] as num?)?.toInt()),
            rating: Value((raw['rating'] as num?)?.toDouble()),
            notes: Value(raw['notes']?.toString()),
            createdAt: Value((raw['created_at'] as num?)?.toInt() ?? 0),
          );
          await db.sessionDao.insertReadCycle(companion);
          readCyclesMerged++;
        }
      }

      // 8. Restore ReadingChallenges (LWW)
      final existingChallenges =
          await db.sessionDao.getAllReadingChallenges(includeDeleted: true);
      final challengeMap = {for (final c in existingChallenges) c.id: c};

      for (final raw in snapshot.readingChallenges) {
        final id = raw['id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final updatedAt = (raw['updated_at'] as num?)?.toInt() ?? 0;
        final existing = challengeMap[id];

        if (existing == null || updatedAt >= existing.updatedAt) {
          final companion = ReadingChallengesCompanion(
            id: Value(id),
            title: Value(raw['title']?.toString() ?? 'Reading Challenge'),
            description: Value(raw['description']?.toString()),
            metricType: Value(raw['metric_type']?.toString() ?? 'books'),
            targetValue: Value((raw['target_value'] as num?)?.toInt() ?? 10),
            startDateMs: Value((raw['start_date_ms'] as num?)?.toInt() ?? 0),
            endDateMs: Value((raw['end_date_ms'] as num?)?.toInt() ?? 0),
            filterFormat: Value(raw['filter_format']?.toString()),
            filterShelfId: Value(raw['filter_shelf_id']?.toString()),
            createdAt: Value((raw['created_at'] as num?)?.toInt() ?? 0),
            updatedAt: Value(updatedAt),
            deletedAt: Value((raw['deleted_at'] as num?)?.toInt()),
          );
          await db.sessionDao.upsertReadingChallenge(companion);
          challengesMerged++;
        }
      }

      return RestoreResult(
        success: true,
        booksMerged: booksMerged,
        shelvesMerged: shelvesMerged,
        sessionsMerged: sessionsMerged,
        notesMerged: notesMerged,
        readCyclesMerged: readCyclesMerged,
        challengesMerged: challengesMerged,
        message: 'Successfully merged backup data idempotently.',
      );
    });
  }

  BooksCompanion _bookCompanionFromRaw(
    Map<String, dynamic> raw, {
    required String targetId,
    required int updatedAt,
  }) {
    return BooksCompanion(
      id: Value(targetId),
      isbn13: Value(raw['isbn13']?.toString()),
      title: Value(raw['title']?.toString() ?? 'Untitled'),
      subtitle: Value(raw['subtitle']?.toString()),
      description: Value(raw['description']?.toString()),
      publisher: Value(raw['publisher']?.toString()),
      publishYear: Value(raw['publish_year']?.toString()),
      authors: Value(raw['authors']?.toString() ?? '[]'),
      pageCount: Value((raw['page_count'] as num?)?.toInt() ?? 250),
      format: Value(raw['format']?.toString() ?? 'paperback'),
      status: Value(raw['status']?.toString() ?? 'tbr'),
      finishedAt: Value((raw['finished_at'] as num?)?.toInt()),
      seriesName: Value(raw['series_name']?.toString()),
      seriesIndex: Value((raw['series_index'] as num?)?.toDouble()),
      coverPath: Value(raw['cover_path']?.toString()),
      backCoverPath: Value(raw['back_cover_path']?.toString()),
      customSpinePath: Value(raw['custom_spine_path']?.toString()),
      pdfPath: Value(raw['pdf_path']?.toString()),
      audioPath: Value(raw['audio_path']?.toString()),
      lastReadPage: Value((raw['last_read_page'] as num?)?.toInt() ?? 1),
      lastReadParagraphIndex:
          Value((raw['last_read_paragraph_index'] as num?)?.toInt()),
      totalDurationMinutes:
          Value((raw['total_duration_minutes'] as num?)?.toInt()),
      listenedDurationMinutes:
          Value((raw['listened_duration_minutes'] as num?)?.toInt()),
      lentAt: Value((raw['lent_at'] as num?)?.toInt()),
      remindAfterDays: Value((raw['remind_after_days'] as num?)?.toInt()),
      spineColorHex:
          Value((raw['spine_color_hex'] as num?)?.toInt() ?? 0xFF123456),
      spineTextHex:
          Value((raw['spine_text_hex'] as num?)?.toInt() ?? 0xFFFFFFFF),
      rating: Value((raw['rating'] as num?)?.toDouble()),
      ratingPlot: Value((raw['rating_plot'] as num?)?.toDouble()),
      ratingCharacters: Value((raw['rating_characters'] as num?)?.toDouble()),
      ratingWriting: Value((raw['rating_writing'] as num?)?.toDouble()),
      ratingPacing: Value((raw['rating_pacing'] as num?)?.toDouble()),
      lastReadAt: Value((raw['last_read_at'] as num?)?.toInt()),
      createdAt: Value((raw['created_at'] as num?)?.toInt() ?? 0),
      updatedAt: Value(updatedAt),
      deletedAt: Value((raw['deleted_at'] as num?)?.toInt()),
    );
  }

  List<BackupFieldDiff> _computeBookFieldDiffs(
    Book existing,
    Map<String, dynamic> raw,
  ) {
    final diffs = <BackupFieldDiff>[];
    final incomingTitle = raw['title']?.toString() ?? 'Untitled';
    if (existing.title != incomingTitle) {
      diffs.add(BackupFieldDiff(
        fieldLabel: 'Title',
        localValue: existing.title,
        incomingValue: incomingTitle,
      ));
    }

    final incomingStatus = raw['status']?.toString() ?? 'tbr';
    if (existing.status != incomingStatus) {
      diffs.add(BackupFieldDiff(
        fieldLabel: 'Status',
        localValue: existing.status,
        incomingValue: incomingStatus,
      ));
    }

    final incomingFormat = raw['format']?.toString() ?? 'paperback';
    if (existing.format != incomingFormat) {
      diffs.add(BackupFieldDiff(
        fieldLabel: 'Format',
        localValue: existing.format,
        incomingValue: incomingFormat,
      ));
    }

    final incomingPage = (raw['last_read_page'] as num?)?.toInt() ?? 1;
    final incomingListened =
        (raw['listened_duration_minutes'] as num?)?.toInt();
    if (existing.format == 'audiobook' || incomingFormat == 'audiobook') {
      final localMin = existing.listenedDurationMinutes ?? 0;
      final incMin = incomingListened ?? 0;
      if (localMin != incMin) {
        diffs.add(BackupFieldDiff(
          fieldLabel: 'Listened Minutes',
          localValue: '${localMin}m',
          incomingValue: '${incMin}m',
        ));
      }
    } else if (existing.lastReadPage != incomingPage) {
      diffs.add(BackupFieldDiff(
        fieldLabel: 'Progress Page',
        localValue: 'p. ${existing.lastReadPage}',
        incomingValue: 'p. $incomingPage',
      ));
    }

    final incomingRating = (raw['rating'] as num?)?.toDouble();
    if (existing.rating != incomingRating) {
      diffs.add(BackupFieldDiff(
        fieldLabel: 'Rating',
        localValue: existing.rating?.toStringAsFixed(2) ?? 'Unrated',
        incomingValue: incomingRating?.toStringAsFixed(2) ?? 'Unrated',
      ));
    }

    final incomingAudio = raw['audio_path']?.toString();
    if (existing.audioPath != incomingAudio) {
      diffs.add(BackupFieldDiff(
        fieldLabel: 'Audiobook File',
        localValue: existing.audioPath ?? 'None',
        incomingValue: incomingAudio ?? 'None',
      ));
    }

    final localDeleted = existing.deletedAt != null;
    final incomingDeleted = raw['deleted_at'] != null;
    if (localDeleted != incomingDeleted) {
      diffs.add(BackupFieldDiff(
        fieldLabel: 'Archive State',
        localValue: localDeleted ? 'Deleted' : 'Active',
        incomingValue: incomingDeleted ? 'Deleted' : 'Active',
      ));
    }

    return diffs;
  }
}
