import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/database.dart';

/// Represents a tracked book series with canonical ordering and progress metrics.
class SeriesGroup {
  final String seriesName;
  final List<Book> books;
  final int finishedCount;
  final int totalCount;
  final double completionRatio;
  final int completionPercent;
  final Book? nextUnread;

  const SeriesGroup({
    required this.seriesName,
    required this.books,
    required this.finishedCount,
    required this.totalCount,
    required this.completionRatio,
    required this.completionPercent,
    required this.nextUnread,
  });
}

/// Pure function transforming a list of [Book] records into sorted [SeriesGroup]s.
///
/// - Skips deleted books and books with null/empty `seriesName`.
/// - Sorts entries within each series by `REAL` `seriesIndex` ascending
///   (supporting fractional novellas like `#0.5`, `#1`, `#1.5`), with `null` indices last.
/// - Counts only `'finished'` entries in [finishedCount].
/// - Picks [nextUnread] as the first entry whose status is neither `'finished'` nor `'dnf'`.
List<SeriesGroup> buildSeriesGroups(List<Book> books) {
  final grouped = <String, List<Book>>{};
  for (final book in books) {
    if (book.deletedAt != null) continue;
    final name = book.seriesName?.trim();
    if (name == null || name.isEmpty) continue;
    grouped.putIfAbsent(name, () => <Book>[]).add(book);
  }

  final groups = <SeriesGroup>[];
  for (final entry in grouped.entries) {
    final sortedBooks = List<Book>.from(entry.value)
      ..sort((a, b) {
        if (a.seriesIndex == null && b.seriesIndex == null) {
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        }
        if (a.seriesIndex == null) return 1;
        if (b.seriesIndex == null) return -1;
        final idxCmp = a.seriesIndex!.compareTo(b.seriesIndex!);
        if (idxCmp != 0) return idxCmp;
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });

    final finishedCount =
        sortedBooks.where((b) => b.status == 'finished').length;
    final totalCount = sortedBooks.length;
    final completionRatio =
        totalCount == 0 ? 0.0 : (finishedCount / totalCount).clamp(0.0, 1.0);
    final completionPercent = (completionRatio * 100).round();

    Book? nextUnread;
    for (final b in sortedBooks) {
      if (b.status != 'finished' && b.status != 'dnf') {
        nextUnread = b;
        break;
      }
    }

    groups.add(
      SeriesGroup(
        seriesName: entry.key,
        books: sortedBooks,
        finishedCount: finishedCount,
        totalCount: totalCount,
        completionRatio: completionRatio,
        completionPercent: completionPercent,
        nextUnread: nextUnread,
      ),
    );
  }

  groups.sort(
    (a, b) => a.seriesName.toLowerCase().compareTo(b.seriesName.toLowerCase()),
  );
  return groups;
}

/// Reactive stream of all active (non-deleted) books from [bookDaoProvider].
final allBooksStreamProvider = StreamProvider<List<Book>>((ref) {
  return ref.watch(bookDaoProvider).watchAllBooks();
});

/// Reactive series tracker provider grouping all series books canonically.
final seriesListProvider = Provider<AsyncValue<List<SeriesGroup>>>((ref) {
  return ref.watch(allBooksStreamProvider).whenData(buildSeriesGroups);
});
