/// Pure Dart projection representing a book checked for lending status.
class LendingBookRecord {
  final String id;
  final String title;
  final String status;
  final String? borrowerName;
  final int? lentAt;
  final int? remindAfterDays;

  const LendingBookRecord({
    required this.id,
    required this.title,
    required this.status,
    this.borrowerName,
    this.lentAt,
    this.remindAfterDays,
  });
}

/// Evaluated lending metrics for a single lent-out book.
class LendingBookStatus {
  final LendingBookRecord book;
  final int daysOut;
  final int? dueAtMs;
  final bool isOverdue;
  final int daysOverdue;
  final int? daysUntilDue;

  const LendingBookStatus({
    required this.book,
    required this.daysOut,
    required this.dueAtMs,
    required this.isOverdue,
    required this.daysOverdue,
    required this.daysUntilDue,
  });
}

/// Summary metrics for the Lending Dashboard.
class LendingDashboardSummary {
  final List<LendingBookStatus> items;
  final int totalLent;
  final int overdueCount;

  const LendingDashboardSummary({
    required this.items,
    required this.totalLent,
    required this.overdueCount,
  });
}

/// Pure Dart calculator for lent duration, due dates, and overdue sorting.
class LendingStatusHelper {
  const LendingStatusHelper._();

  static const int _msPerDay = 86400000;

  static int? computeDueAtMs(int? lentAt, int? remindAfterDays) {
    if (lentAt == null || remindAfterDays == null || remindAfterDays <= 0) {
      return null;
    }
    return lentAt + (remindAfterDays * _msPerDay);
  }

  static bool isOverdue({
    required String status,
    required int? lentAt,
    required int? remindAfterDays,
    required int nowMs,
  }) {
    if (status.toLowerCase() != 'lent') return false;
    final dueAt = computeDueAtMs(lentAt, remindAfterDays);
    if (dueAt == null) return false;
    return nowMs > dueAt;
  }

  static LendingBookStatus evaluateBook(
    LendingBookRecord book, {
    required int nowMs,
  }) {
    final daysOut = book.lentAt == null || nowMs <= book.lentAt!
        ? 0
        : (nowMs - book.lentAt!) ~/ _msPerDay;

    final dueAt = computeDueAtMs(book.lentAt, book.remindAfterDays);
    if (dueAt == null) {
      return LendingBookStatus(
        book: book,
        daysOut: daysOut,
        dueAtMs: null,
        isOverdue: false,
        daysOverdue: 0,
        daysUntilDue: null,
      );
    }

    final overdue = book.status.toLowerCase() == 'lent' && nowMs > dueAt;
    if (overdue) {
      final daysOver = ((nowMs - dueAt) / _msPerDay).ceil();
      return LendingBookStatus(
        book: book,
        daysOut: daysOut,
        dueAtMs: dueAt,
        isOverdue: true,
        daysOverdue: daysOver < 1 ? 1 : daysOver,
        daysUntilDue: 0,
      );
    }

    final remaining = ((dueAt - nowMs) / _msPerDay).ceil();
    return LendingBookStatus(
      book: book,
      daysOut: daysOut,
      dueAtMs: dueAt,
      isOverdue: false,
      daysOverdue: 0,
      daysUntilDue: remaining < 0 ? 0 : remaining,
    );
  }

  /// Summarizes all lent books, sorting overdue books first by urgency.
  static LendingDashboardSummary summarize(
    Iterable<LendingBookRecord> books, {
    required int nowMs,
  }) {
    final lent = books
        .where((b) => b.status.toLowerCase() == 'lent')
        .map((b) => evaluateBook(b, nowMs: nowMs))
        .toList();

    lent.sort((a, b) {
      if (a.isOverdue != b.isOverdue) {
        return a.isOverdue ? -1 : 1;
      }
      if (a.isOverdue && b.isOverdue) {
        final overCmp = b.daysOverdue.compareTo(a.daysOverdue);
        if (overCmp != 0) return overCmp;
      }
      return b.daysOut.compareTo(a.daysOut);
    });

    final overdueCount = lent.where((i) => i.isOverdue).length;
    return LendingDashboardSummary(
      items: lent,
      totalLent: lent.length,
      overdueCount: overdueCount,
    );
  }
}
