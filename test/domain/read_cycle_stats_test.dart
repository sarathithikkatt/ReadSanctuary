import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/domain/entities/read_cycle_entity.dart';
import 'package:readsanctuary/domain/models/read_cycle_stats.dart';

void main() {
  group('ReadCycleStatsHelper', () {
    test(
        'counts finished books without cycles and reread cycles without double-counting',
        () {
      final jan2025 = DateTime(2025, 1, 15).millisecondsSinceEpoch;
      final feb2026 = DateTime(2026, 2, 10).millisecondsSinceEpoch;
      final nov2026 = DateTime(2026, 11, 20).millisecondsSinceEpoch;

      final start2026 = DateTime(2026, 1, 1).millisecondsSinceEpoch;
      final end2026 = DateTime(2027, 1, 1).millisecondsSinceEpoch;

      final books = [
        // Book A: finished in 2025, reread in Feb 2026 and Nov 2026 via cycles
        BookCompletionRecord(
          id: 'book-a',
          status: 'finished',
          finishedAt: jan2025,
          updatedAt: nov2026,
        ),
        // Book B: finished normally in 2026 with zero ReadCycle rows
        BookCompletionRecord(
          id: 'book-b',
          status: 'finished',
          finishedAt: feb2026,
          updatedAt: feb2026,
        ),
        // Book C: finished in Feb 2026 AND also has Cycle #1 matching feb2026 (must count once!)
        BookCompletionRecord(
          id: 'book-c',
          status: 'finished',
          finishedAt: feb2026,
          updatedAt: feb2026,
        ),
        // Book D: currently reading, no cycles
        BookCompletionRecord(
          id: 'book-d',
          status: 'reading',
          finishedAt: null,
          updatedAt: nov2026,
        ),
      ];

      final cycles = [
        ReadCycleEntity(
          id: 'c1',
          bookId: 'book-a',
          cycleNumber: 1,
          finishedAt: jan2025,
          createdAt: jan2025,
        ),
        ReadCycleEntity(
          id: 'c2',
          bookId: 'book-a',
          cycleNumber: 2,
          finishedAt: feb2026,
          createdAt: feb2026,
        ),
        ReadCycleEntity(
          id: 'c3',
          bookId: 'book-a',
          cycleNumber: 3,
          finishedAt: nov2026,
          createdAt: nov2026,
        ),
        ReadCycleEntity(
          id: 'c4',
          bookId: 'book-c',
          cycleNumber: 1,
          finishedAt: feb2026,
          createdAt: feb2026,
        ),
      ];

      final summary2026 = ReadCycleStatsHelper.summarizePeriod(
        books: books,
        cycles: cycles,
        startMs: start2026,
        endMs: end2026,
      );

      // Book A had 2 rereads in 2026, Book B had 1 initial read, Book C had 1 initial read -> 4 total
      expect(summary2026.totalCompletions, 4);
      expect(summary2026.rereadCompletions, 2);
      expect(summary2026.finishedBookIds, {'book-a', 'book-b', 'book-c'});
    });
  });
}
