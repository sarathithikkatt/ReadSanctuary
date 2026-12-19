/// Pure Dart helper for audiobook duration progress calculations and `hh:mm` formatting.
abstract final class AudiobookProgress {
  /// Returns progress ratio in `[0.0, 1.0]` given [listenedDurationMinutes] and [totalDurationMinutes].
  ///
  /// Handles edge cases safely:
  /// - `totalDurationMinutes == null` or `<= 0` -> `0.0`
  /// - `listenedDurationMinutes == null` or `<= 0` -> `0.0`
  /// - `listenedDurationMinutes > totalDurationMinutes` -> clamped to `1.0`
  static double calculateRatio({
    required int? listenedDurationMinutes,
    required int? totalDurationMinutes,
  }) {
    if (totalDurationMinutes == null || totalDurationMinutes <= 0) {
      return 0.0;
    }
    if (listenedDurationMinutes == null || listenedDurationMinutes <= 0) {
      return 0.0;
    }
    return (listenedDurationMinutes / totalDurationMinutes).clamp(0.0, 1.0);
  }

  /// Returns integer completion percentage `[0, 100]`.
  static int calculatePercent({
    required int? listenedDurationMinutes,
    required int? totalDurationMinutes,
  }) {
    return (calculateRatio(
              listenedDurationMinutes: listenedDurationMinutes,
              totalDurationMinutes: totalDurationMinutes,
            ) *
            100)
        .round()
        .clamp(0, 100);
  }

  /// Formats minutes into `hh:mm` (e.g., `90` -> `'01:30'`, `0` -> `'00:00'`).
  static String formatHhMm(int? totalMinutes) {
    final safeMinutes = (totalMinutes ?? 0) < 0 ? 0 : (totalMinutes ?? 0);
    final hours = safeMinutes ~/ 60;
    final mins = safeMinutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
  }

  /// Parses an `hh:mm` string (or plain integer minutes) into total minutes.
  /// Returns `null` if invalid or negative.
  static int? parseHhMm(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.contains(':')) {
      final parts = trimmed.split(':');
      if (parts.length != 2) return null;
      final hours = int.tryParse(parts[0].trim());
      final mins = int.tryParse(parts[1].trim());
      if (hours == null ||
          mins == null ||
          hours < 0 ||
          mins < 0 ||
          mins >= 60) {
        return null;
      }
      return hours * 60 + mins;
    }
    final minsOnly = int.tryParse(trimmed);
    if (minsOnly == null || minsOnly < 0) return null;
    return minsOnly;
  }
}
