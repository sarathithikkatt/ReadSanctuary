import '../local/database.dart';

/// User-selectable resolution strategy for a conflicting record during `.rsbk` restore.
enum ConflictResolution {
  useBackup,
  keepLocal,
}

/// Single field difference between a local record and an incoming backup record.
class BackupFieldDiff {
  final String fieldLabel;
  final String localValue;
  final String incomingValue;

  const BackupFieldDiff({
    required this.fieldLabel,
    required this.localValue,
    required this.incomingValue,
  });
}

/// Diff summary and resolution target for a book present in an `.rsbk` snapshot.
class BookConflictItem {
  final String decisionKey;
  final String incomingId;
  final String title;
  final String? isbn13;
  final Book? localBook;
  final Map<String, dynamic> incomingRaw;
  final int localUpdatedAt;
  final int incomingUpdatedAt;
  final List<BackupFieldDiff> fieldDiffs;
  final ConflictResolution defaultResolution;

  const BookConflictItem({
    required this.decisionKey,
    required this.incomingId,
    required this.title,
    this.isbn13,
    this.localBook,
    required this.incomingRaw,
    required this.localUpdatedAt,
    required this.incomingUpdatedAt,
    required this.fieldDiffs,
    required this.defaultResolution,
  });

  bool get isNew => localBook == null;

  bool get isLocalNewer =>
      localBook != null && localUpdatedAt > incomingUpdatedAt;

  bool get isConflict => localBook != null && fieldDiffs.isNotEmpty;
}

/// Full diff preview of an incoming `.rsbk` snapshot against the local SQLite database.
class BackupDiffPreview {
  final int schemaVersion;
  final String appVersion;
  final String deviceId;
  final int exportedAt;
  final List<BookConflictItem> bookChanges;
  final int unchangedBooksCount;
  final int shelvesToAddOrUpdate;
  final int sessionsToAdd;
  final int notesToAdd;
  final int readCyclesToAdd;
  final int challengesToAddOrUpdate;

  const BackupDiffPreview({
    required this.schemaVersion,
    required this.appVersion,
    required this.deviceId,
    required this.exportedAt,
    required this.bookChanges,
    required this.unchangedBooksCount,
    required this.shelvesToAddOrUpdate,
    required this.sessionsToAdd,
    required this.notesToAdd,
    required this.readCyclesToAdd,
    this.challengesToAddOrUpdate = 0,
  });

  int get newBooksCount => bookChanges.where((c) => c.isNew).length;

  int get modifiedBooksCount => bookChanges.where((c) => !c.isNew).length;

  int get localNewerConflictsCount =>
      bookChanges.where((c) => c.isLocalNewer).length;

  bool get hasAnyChanges =>
      bookChanges.isNotEmpty ||
      shelvesToAddOrUpdate > 0 ||
      sessionsToAdd > 0 ||
      notesToAdd > 0 ||
      readCyclesToAdd > 0 ||
      challengesToAddOrUpdate > 0;

  Map<String, ConflictResolution> defaultDecisions() => {
        for (final item in bookChanges)
          item.decisionKey: item.defaultResolution,
      };
}
