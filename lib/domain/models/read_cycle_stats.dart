import '../entities/read_cycle_entity.dart';

/// Lightweight projection for computing completion counts across books and reread cycles
/// in pure Dart without Flutter or Drift dependencies.
class BookCompletionRecord {
  final String id;
  final String status;
  final int? finishedAt;
  final int updatedAt;

  const BookCompletionRecord({
    required this.id,
    required this.status,
    required this.finishedAt,
    required this.updatedAt,
  });
}

/// Summary of finished reads/rereads inside a date range `[startMs, endMs)`.
class PeriodCompletionSummary {
  final int totalCompletions;
  final Set<String> finishedBookIds;
  final int rereadCompletions;

  const PeriodCompletionSummary({
    required this.totalCompletions,
    required this.finishedBookIds,
    required this.rereadCompletions,
  });
}

/// Pure Dart calculator that counts completed read-throughs (initial + rereads)
/// within a time window without double-counting books that also have logged cycles.
class ReadCycleStatsHelper {
  const ReadCycleStatsHelper._();

  static PeriodCompletionSummary summarizePeriod({
    required Iterable<BookCompletionRecord> books,
    required Iterable<ReadCycleEntity> cycles,
    required int startMs,
    int? endMs,
  }) {
    final cyclesByBook = <String, List<ReadCycleEntity>>{};
    for (final c in cycles) {
      cyclesByBook.putIfAbsent(c.bookId, () => []).add(c);
    }

    int totalCompletions = 0;
    int rereadCompletions = 0;
    final finishedBookIds = <String>{};

    bool inWindow(int ts) {
      if (ts < startMs) return false;
      if (endMs != null && ts >= endMs) return false;
      return true;
    }

    for (final book in books) {
      final bookCycles = cyclesByBook[book.id];
      if (bookCycles != null && bookCycles.isNotEmpty) {
        var matchedCycleInWindow = false;
        for (final cycle in bookCycles) {
          final ts = cycle.finishedAt;
          if (ts != null && inWindow(ts)) {
            totalCompletions++;
            finishedBookIds.add(book.id);
            matchedCycleInWindow = true;
            if (cycle.cycleNumber > 1) {
              rereadCompletions++;
            }
          }
        }
        // If book was marked finished manually in this window without adding a cycle for this finish
        if (!matchedCycleInWindow && book.status == 'finished') {
          final fallbackTs = book.finishedAt ?? book.updatedAt;
          final alreadyRecorded =
              bookCycles.any((c) => c.finishedAt == fallbackTs);
          if (!alreadyRecorded && inWindow(fallbackTs)) {
            totalCompletions++;
            finishedBookIds.add(book.id);
          }
        }
      } else if (book.status == 'finished') {
        final ts = book.finishedAt ?? book.updatedAt;
        if (inWindow(ts)) {
          totalCompletions++;
          finishedBookIds.add(book.id);
        }
      }
    }

    return PeriodCompletionSummary(
      totalCompletions: totalCompletions,
      finishedBookIds: finishedBookIds,
      rereadCompletions: rereadCompletions,
    );
  }
}
