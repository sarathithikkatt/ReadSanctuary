import 'package:drift/drift.dart';

@DataClassName('Book')
@TableIndex(name: 'books_isbn13_idx', columns: {#isbn13})
@TableIndex(name: 'books_status_idx', columns: {#status})
@TableIndex(name: 'books_last_read_at_idx', columns: {#lastReadAt})
class Books extends Table {
  TextColumn get id => text()();
  TextColumn get isbn13 => text().nullable()();
  TextColumn get title => text()();
  TextColumn get subtitle => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get publisher => text().nullable()();
  TextColumn get publishYear => text().nullable()();
  TextColumn get authors =>
      text()(); // JSON array of author names e.g. ["Author"]
  IntColumn get pageCount => integer().withDefault(const Constant(250))();
  TextColumn get format => text().withDefault(
      const Constant('paperback'))(); // paperback, hardcover, ebook, audiobook
  TextColumn get status => text()(); // tbr, reading, finished, dnf, lent
  IntColumn get finishedAt =>
      integer().nullable()(); // Unix epoch ms when finished reading
  TextColumn get seriesName => text().nullable()();
  RealColumn get seriesIndex =>
      real().nullable()(); // Fractional float e.g. 0.5, 1.0, 1.5, 2.0
  TextColumn get coverPath => text()
      .nullable()(); // Relative path to local cover image in media/covers/
  TextColumn get backCoverPath => text()
      .nullable()(); // Relative path to local back cover image in media/covers/
  TextColumn get customSpinePath =>
      text().nullable()(); // Relative path to user spine image in media/spines/
  TextColumn get pdfPath => text()
      .nullable()(); // Relative path to local PDF/EPUB file in media/pdfs/
  TextColumn get audioPath => text()
      .nullable()(); // Relative path to local audiobook file in media/audiobooks/ (Schema v8)
  IntColumn get lastReadPage => integer()
      .withDefault(const Constant(1))(); // Last read page index (1-based)
  IntColumn get lastReadParagraphIndex =>
      integer().nullable()(); // EPUB paragraph index (0-based, Schema v7)
  IntColumn get totalDurationMinutes =>
      integer().nullable()(); // Audiobook total duration in minutes (Schema v7)
  IntColumn get listenedDurationMinutes => integer()
      .nullable()(); // Audiobook listened duration in minutes (Schema v7)
  IntColumn get lentAt => integer()
      .nullable()(); // Unix epoch ms when book was lent out (Schema v7)
  IntColumn get remindAfterDays => integer()
      .nullable()(); // Days after lentAt to trigger reminder (Schema v7)
  IntColumn get spineColorHex => integer()(); // ARGB int
  IntColumn get spineTextHex =>
      integer()(); // Contrasting ARGB int for typography
  RealColumn get rating => real().nullable()(); // 0.0 to 5.0 (0.25 steps)
  RealColumn get ratingPlot => real().nullable()(); // 0.0 to 5.0 (0.25 steps)
  RealColumn get ratingCharacters =>
      real().nullable()(); // 0.0 to 5.0 (0.25 steps)
  RealColumn get ratingWriting =>
      real().nullable()(); // 0.0 to 5.0 (0.25 steps)
  RealColumn get ratingPacing => real().nullable()(); // 0.0 to 5.0 (0.25 steps)
  IntColumn get lastReadAt =>
      integer().nullable()(); // Unix epoch ms of last reading activity
  IntColumn get createdAt => integer()(); // Unix epoch ms
  IntColumn get updatedAt => integer()(); // Unix epoch ms
  IntColumn get deletedAt =>
      integer().nullable()(); // Unix epoch ms for soft delete

  @override
  Set<Column> get primaryKey => {id};
}
