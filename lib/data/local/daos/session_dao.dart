import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/book_notes.dart';
import '../tables/read_cycles.dart';
import '../tables/reading_challenges.dart';
import '../tables/reading_sessions.dart';

part 'session_dao.g.dart';

@DriftAccessor(
    tables: [ReadingSessions, BookNotes, ReadCycles, ReadingChallenges])
class SessionDao extends DatabaseAccessor<AppDatabase> with _$SessionDaoMixin {
  SessionDao(super.db);

  Stream<List<ReadingSession>> watchSessionsForBook(String bookId) {
    return (select(readingSessions)
          ..where((t) => t.bookId.equals(bookId))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.startTime, mode: OrderingMode.desc)
          ]))
        .watch();
  }

  Future<List<ReadingSession>> getSessionsForBook(String bookId) {
    return (select(readingSessions)
          ..where((t) => t.bookId.equals(bookId))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.startTime, mode: OrderingMode.desc)
          ]))
        .get();
  }

  Stream<List<ReadingSession>> watchAllSessions() {
    return (select(readingSessions)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.startTime, mode: OrderingMode.desc)
          ]))
        .watch();
  }

  Future<List<ReadingSession>> getAllSessions() {
    return (select(readingSessions)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.startTime, mode: OrderingMode.desc)
          ]))
        .get();
  }

  Future<int> insertSession(Insertable<ReadingSession> session) {
    return into(readingSessions).insert(session);
  }

  Future<int> deleteSession(String id) {
    return (delete(readingSessions)..where((t) => t.id.equals(id))).go();
  }

  Stream<List<BookNote>> watchNotesForBook(String bookId) {
    return (select(bookNotes)
          ..where((t) => t.bookId.equals(bookId))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)
          ]))
        .watch();
  }

  Future<List<BookNote>> getNotesForBook(String bookId) {
    return (select(bookNotes)
          ..where((t) => t.bookId.equals(bookId))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)
          ]))
        .get();
  }

  Future<int> insertNote(Insertable<BookNote> note) {
    return into(bookNotes).insert(note);
  }

  Future<bool> updateNote(Insertable<BookNote> note) {
    return update(bookNotes).replace(note);
  }

  Future<int> deleteNote(String id) {
    return (delete(bookNotes)..where((t) => t.id.equals(id))).go();
  }

  /// Streams all bookmarks for a specific book ordered ascending by page number.
  Stream<List<BookNote>> watchBookmarksForBook(String bookId) {
    return (select(bookNotes)
          ..where(
              (t) => t.bookId.equals(bookId) & t.noteType.equals('bookmark'))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.pageNumber, mode: OrderingMode.asc)
          ]))
        .watch();
  }

  /// Fetches all bookmarks for a specific book ordered ascending by page number.
  Future<List<BookNote>> getBookmarksForBook(String bookId) {
    return (select(bookNotes)
          ..where(
              (t) => t.bookId.equals(bookId) & t.noteType.equals('bookmark'))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.pageNumber, mode: OrderingMode.asc)
          ]))
        .get();
  }

  /// Deletes a bookmark for a specific book and page number.
  Future<int> deleteBookmarkForPage(String bookId, int pageNumber) {
    return (delete(bookNotes)
          ..where((t) =>
              t.bookId.equals(bookId) &
              t.noteType.equals('bookmark') &
              t.pageNumber.equals(pageNumber)))
        .go();
  }

  /// Watches all saved quote/highlight notes for [bookId].
  Stream<List<BookNote>> watchQuotesForBook(String bookId) {
    return (select(bookNotes)
          ..where((t) => t.bookId.equals(bookId) & t.noteType.equals('quote'))
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.asc)
          ]))
        .watch();
  }

  /// Fetches all saved quote/highlight notes for [bookId].
  Future<List<BookNote>> getQuotesForBook(String bookId) {
    return (select(bookNotes)
          ..where((t) => t.bookId.equals(bookId) & t.noteType.equals('quote'))
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.asc)
          ]))
        .get();
  }

  /// Updates highlight color and/or reader annotation for a saved note.
  Future<int> updateBookNoteHighlight({
    required String id,
    String? highlightColor,
    String? annotation,
  }) {
    return (update(bookNotes)..where((t) => t.id.equals(id))).write(
      BookNotesCompanion(
        highlightColor: Value(highlightColor),
        annotation: Value(annotation),
      ),
    );
  }

  /// Watches all reread / completion cycles for [bookId].
  Stream<List<ReadCycle>> watchReadCyclesForBook(String bookId) {
    return (select(readCycles)
          ..where((t) => t.bookId.equals(bookId))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.cycleNumber, mode: OrderingMode.asc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.asc),
          ]))
        .watch();
  }

  /// Fetches all reread / completion cycles for [bookId].
  Future<List<ReadCycle>> getReadCyclesForBook(String bookId) {
    return (select(readCycles)
          ..where((t) => t.bookId.equals(bookId))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.cycleNumber, mode: OrderingMode.asc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.asc),
          ]))
        .get();
  }

  /// Watches all reread cycles across the entire library.
  Stream<List<ReadCycle>> watchAllReadCycles() {
    return (select(readCycles)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.finishedAt, mode: OrderingMode.desc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Fetches all reread cycles across the entire library.
  Future<List<ReadCycle>> getAllReadCycles() {
    return (select(readCycles)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.finishedAt, mode: OrderingMode.desc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<int> insertReadCycle(Insertable<ReadCycle> cycle) {
    return into(readCycles).insert(cycle);
  }

  Future<bool> updateReadCycle(Insertable<ReadCycle> cycle) {
    return update(readCycles).replace(cycle);
  }

  Future<int> deleteReadCycle(String id) {
    return (delete(readCycles)..where((t) => t.id.equals(id))).go();
  }

  /// Streams active (non-deleted) custom reading challenges ordered by end date.
  Stream<List<ReadingChallenge>> watchAllReadingChallenges({
    bool includeDeleted = false,
  }) {
    return (select(readingChallenges)
          ..where((t) =>
              includeDeleted ? const Constant(true) : t.deletedAt.isNull())
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.endDateMs, mode: OrderingMode.asc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Fetches custom reading challenges.
  Future<List<ReadingChallenge>> getAllReadingChallenges({
    bool includeDeleted = false,
  }) {
    return (select(readingChallenges)
          ..where((t) =>
              includeDeleted ? const Constant(true) : t.deletedAt.isNull())
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.endDateMs, mode: OrderingMode.asc),
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<int> upsertReadingChallenge(Insertable<ReadingChallenge> challenge) {
    return into(readingChallenges).insertOnConflictUpdate(challenge);
  }

  Future<int> softDeleteReadingChallenge(String id) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (update(readingChallenges)..where((t) => t.id.equals(id))).write(
      ReadingChallengesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }
}
