import '../../core/utils/formatters.dart';
import 'database.dart';

/// Shared helper for ISBN-10 -> ISBN-13 normalization and `(title, author)` duplicate matching.
abstract final class BookDuplicateDetector {
  /// Normalizes an ISBN-10 or ISBN-13 string into canonical 13-digit ISBN-13.
  /// Returns `null` if the input cannot be parsed as a valid 10- or 13-digit ISBN.
  static String? normalizeToIsbn13(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.replaceAll(RegExp(r'[^0-9Xx]'), '').toUpperCase();
    if (cleaned.length == 13) {
      if (RegExp(r'^\d{13}$').hasMatch(cleaned)) {
        return cleaned;
      }
      return null;
    }
    if (cleaned.length == 10) {
      final core = cleaned.substring(0, 9);
      if (!RegExp(r'^\d{9}$').hasMatch(core)) return null;
      final prefix12 = '978$core';
      int sum = 0;
      for (int i = 0; i < 12; i++) {
        final digit = int.parse(prefix12[i]);
        sum += digit * (i.isEven ? 1 : 3);
      }
      final checkDigit = (10 - (sum % 10)) % 10;
      return '$prefix12$checkDigit';
    }
    return null;
  }

  /// Normalizes a title or author string for case- and punctuation-insensitive comparison.
  static String normalizeText(String raw) {
    final withoutApostrophes = raw.replaceAll(RegExp(r"['’`´]"), '');
    final alnumSpaced = withoutApostrophes
        .toLowerCase()
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ');
    return alnumSpaced.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Normalizes a list of author names into a set of non-empty normalized tokens.
  static Set<String> normalizeAuthors(Iterable<String> authors) {
    final result = <String>{};
    for (final a in authors) {
      final norm = normalizeText(a);
      if (norm.isNotEmpty && norm != 'unknown' && norm != 'unknown author') {
        result.add(norm);
      }
    }
    return result;
  }

  /// Checks whether two `(title, authors)` pairs refer to the same work.
  static bool matchesTitleAndAuthors({
    required String titleA,
    required List<String> authorsA,
    required String titleB,
    required List<String> authorsB,
  }) {
    final normTitleA = normalizeText(titleA);
    final normTitleB = normalizeText(titleB);
    if (normTitleA.isEmpty || normTitleA != normTitleB) {
      return false;
    }

    final normAuthorsA = normalizeAuthors(authorsA);
    final normAuthorsB = normalizeAuthors(authorsB);
    if (normAuthorsA.isEmpty || normAuthorsB.isEmpty) {
      return true;
    }
    return normAuthorsA.intersection(normAuthorsB).isNotEmpty;
  }

  /// Finds the first matching [Book] in [existingBooks] by ISBN-13 or normalized `(title, author)`.
  /// Ignores soft-deleted rows (`deletedAt != null`).
  static ({Book book, String reason})? findMatch({
    required List<Book> existingBooks,
    String? isbn,
    required String title,
    required List<String> authors,
  }) {
    final targetIsbn13 = normalizeToIsbn13(isbn);

    if (targetIsbn13 != null) {
      for (final existing in existingBooks) {
        if (existing.deletedAt != null) continue;
        final existingIsbn13 = normalizeToIsbn13(existing.isbn13);
        if (existingIsbn13 != null && existingIsbn13 == targetIsbn13) {
          return (book: existing, reason: 'ISBN-13 match ($targetIsbn13)');
        }
      }
    }

    for (final existing in existingBooks) {
      if (existing.deletedAt != null) continue;
      final existingAuthors = Formatters.parseAuthors(existing.authors);
      if (matchesTitleAndAuthors(
        titleA: title,
        authorsA: authors,
        titleB: existing.title,
        authorsB: existingAuthors,
      )) {
        return (book: existing, reason: 'Title & author match');
      }
    }

    return null;
  }
}
