import '../entities/read_cycle_entity.dart';
import '../entities/reading_challenge_entity.dart';
import 'read_cycle_stats.dart';

/// Pure Dart book metadata projection for evaluating custom reading challenges.
class ChallengeBookRecord {
  final String id;
  final String format;
  final String status;
  final int? finishedAt;
  final int updatedAt;

  const ChallengeBookRecord({
    required this.id,
    required this.format,
    required this.status,
    required this.finishedAt,
    required this.updatedAt,
  });
}

/// Pure Dart reading session projection for evaluating page/minute challenges.
class ChallengeSessionRecord {
  final String bookId;
  final int startTime;
  final int durationSeconds;
  final int startPage;
  final int endPage;

  const ChallengeSessionRecord({
    required this.bookId,
    required this.startTime,
    required this.durationSeconds,
    required this.startPage,
    required this.endPage,
  });
}

/// Computed progress snapshot for a single [ReadingChallengeEntity].
class ChallengeEvaluation {
  final ReadingChallengeEntity challenge;
  final int currentValue;
  final int targetValue;
  final double ratio;

  const ChallengeEvaluation({
    required this.challenge,
    required this.currentValue,
    required this.targetValue,
    required this.ratio,
  });

  bool get isCompleted => currentValue >= targetValue;

  int daysRemaining(int nowMs) {
    final diff = challenge.endDateMs - nowMs;
    if (diff <= 0) return 0;
    return (diff / 86400000).ceil();
  }
}

/// Pure Dart calculator evaluating progress toward custom reading challenges.
class ReadingChallengeProgressHelper {
  const ReadingChallengeProgressHelper._();

  static ChallengeEvaluation evaluate({
    required ReadingChallengeEntity challenge,
    required Iterable<ChallengeBookRecord> books,
    required Iterable<ChallengeSessionRecord> sessions,
    required Iterable<ReadCycleEntity> cycles,
    Set<String>? shelfBookIds,
  }) {
    final safeTarget = challenge.targetValue < 1 ? 1 : challenge.targetValue;
    final formatFilter = challenge.filterFormat?.trim().toLowerCase();
    final hasFormatFilter = formatFilter != null && formatFilter.isNotEmpty;
    final hasShelfFilter =
        challenge.filterShelfId != null && challenge.filterShelfId!.isNotEmpty;

    final eligibleBooks = <ChallengeBookRecord>[];
    final eligibleBookIds = <String>{};

    for (final book in books) {
      if (hasFormatFilter && !matchesFormat(book.format, formatFilter)) {
        continue;
      }
      if (hasShelfFilter &&
          (shelfBookIds == null || !shelfBookIds.contains(book.id))) {
        continue;
      }
      eligibleBooks.add(book);
      eligibleBookIds.add(book.id);
    }

    int current = 0;
    switch (challenge.metricType.toLowerCase()) {
      case 'pages':
        for (final s in sessions) {
          if (!eligibleBookIds.contains(s.bookId)) continue;
          if (s.startTime < challenge.startDateMs ||
              s.startTime > challenge.endDateMs) {
            continue;
          }
          final delta = s.endPage - s.startPage;
          if (delta > 0) current += delta;
        }
        break;

      case 'minutes':
        var totalSeconds = 0;
        for (final s in sessions) {
          if (!eligibleBookIds.contains(s.bookId)) continue;
          if (s.startTime < challenge.startDateMs ||
              s.startTime > challenge.endDateMs) {
            continue;
          }
          if (s.durationSeconds > 0) totalSeconds += s.durationSeconds;
        }
        current = totalSeconds ~/ 60;
        break;

      case 'books':
      default:
        final summary = ReadCycleStatsHelper.summarizePeriod(
          books: eligibleBooks.map(
            (b) => BookCompletionRecord(
              id: b.id,
              status: b.status,
              finishedAt: b.finishedAt,
              updatedAt: b.updatedAt,
            ),
          ),
          cycles: cycles.where((c) => eligibleBookIds.contains(c.bookId)),
          startMs: challenge.startDateMs,
          endMs: challenge.endDateMs + 1,
        );
        current = summary.totalCompletions;
        break;
    }

    return ChallengeEvaluation(
      challenge: challenge,
      currentValue: current,
      targetValue: safeTarget,
      ratio: (current / safeTarget).clamp(0.0, 1.0),
    );
  }

  /// Returns whether [actualFormat] matches [filterFormat].
  ///
  /// Supports `null`/empty/`'all'` (matches everything), `'physical'` (matches
  /// paperback or hardcover), or an exact case-insensitive format match.
  static bool matchesFormat(String actualFormat, String? filterFormat) {
    final filter = filterFormat?.trim().toLowerCase() ?? 'all';
    if (filter.isEmpty || filter == 'all') return true;
    final actual = actualFormat.trim().toLowerCase();
    if (filter == 'physical') {
      return actual == 'paperback' || actual == 'hardcover';
    }
    return actual == filter;
  }
}
