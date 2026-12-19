import 'dart:math' as math;

/// Length brackets supported by the TBR Pick-Next Roulette.
enum TbrLengthBucket {
  any('Any Length'),
  short('Short (≤250p)'),
  medium('Medium (251–450p)'),
  epic('Epic (450p+)');

  final String label;
  const TbrLengthBucket(this.label);

  bool matches(int pageCount) {
    switch (this) {
      case TbrLengthBucket.any:
        return true;
      case TbrLengthBucket.short:
        return pageCount <= 250;
      case TbrLengthBucket.medium:
        return pageCount > 250 && pageCount <= 450;
      case TbrLengthBucket.epic:
        return pageCount > 450;
    }
  }
}

/// Pure Dart projection of a book eligible for TBR Roulette picking.
class TbrCandidateBook {
  final String id;
  final String title;
  final List<String> authors;
  final int pageCount;
  final String format;
  final String status;
  final String? description;
  final String? seriesName;
  final Set<String> shelfIds;
  final List<String> shelfNames;

  const TbrCandidateBook({
    required this.id,
    required this.title,
    this.authors = const [],
    this.pageCount = 250,
    this.format = 'paperback',
    required this.status,
    this.description,
    this.seriesName,
    this.shelfIds = const {},
    this.shelfNames = const [],
  });
}

/// Filter parameters for the TBR Pick-Next Roulette.
class TbrRouletteCriteria {
  /// 'all', 'physical', 'paperback', 'hardcover', 'ebook', or 'audiobook'.
  final String format;
  final TbrLengthBucket lengthBucket;
  final String? mood;
  final String? customKeyword;
  final String? shelfId;
  final String? excludeBookId;

  const TbrRouletteCriteria({
    this.format = 'all',
    this.lengthBucket = TbrLengthBucket.any,
    this.mood,
    this.customKeyword,
    this.shelfId,
    this.excludeBookId,
  });
}

/// Pure Dart filtering & random selection helper for TBR Pick-Next Roulette.
class TbrRouletteHelper {
  const TbrRouletteHelper._();

  static const Map<String, List<String>> moodPresets = {
    'Cozy': [
      'cozy',
      'warm',
      'gentle',
      'comfort',
      'tea',
      'bakery',
      'village',
      'heartwarming',
    ],
    'Mystery / Thriller': [
      'mystery',
      'thriller',
      'detective',
      'murder',
      'crime',
      'secret',
      'suspense',
      'noir',
    ],
    'Sci-Fi / Fantasy': [
      'fantasy',
      'magic',
      'dragon',
      'space',
      'sci-fi',
      'scifi',
      'galaxy',
      'planet',
      'wizard',
      'empire',
    ],
    'Non-Fiction': [
      'history',
      'biography',
      'science',
      'memoir',
      'philosophy',
      'essay',
      'guide',
      'psychology',
    ],
    'Classics': [
      'classic',
      'literature',
      'gutenberg',
      'century',
      'austen',
      'dickens',
      'classic',
    ],
  };

  /// Returns all TBR books satisfying [criteria].
  static List<TbrCandidateBook> filterCandidates(
    Iterable<TbrCandidateBook> books,
    TbrRouletteCriteria criteria,
  ) {
    final normalizedFormat = criteria.format.trim().toLowerCase();
    final moodKey = criteria.mood?.trim();
    final keyword = criteria.customKeyword?.trim().toLowerCase();

    return books.where((book) {
      if (book.status.toLowerCase() != 'tbr') return false;

      if (normalizedFormat != 'all' && normalizedFormat.isNotEmpty) {
        final actual = book.format.toLowerCase();
        if (normalizedFormat == 'physical') {
          if (actual != 'paperback' && actual != 'hardcover') return false;
        } else if (actual != normalizedFormat) {
          return false;
        }
      }

      if (!criteria.lengthBucket.matches(book.pageCount)) return false;

      if (criteria.shelfId != null &&
          criteria.shelfId!.isNotEmpty &&
          !book.shelfIds.contains(criteria.shelfId)) {
        return false;
      }

      final searchable = [
        book.title,
        book.authors.join(' '),
        book.description ?? '',
        book.seriesName ?? '',
        book.shelfNames.join(' '),
      ].join(' ').toLowerCase();

      if (moodKey != null && moodKey.isNotEmpty) {
        final tokens = moodPresets[moodKey] ?? [moodKey.toLowerCase()];
        final matchesMood =
            tokens.any((token) => searchable.contains(token.toLowerCase()));
        if (!matchesMood) return false;
      }

      if (keyword != null && keyword.isNotEmpty) {
        if (!searchable.contains(keyword)) return false;
      }

      return true;
    }).toList();
  }

  /// Picks a candidate matching [criteria], avoiding repeating [excludeBookId] when alternatives exist.
  static TbrCandidateBook? pickNext(
    Iterable<TbrCandidateBook> books,
    TbrRouletteCriteria criteria, {
    math.Random? random,
  }) {
    final matches = filterCandidates(books, criteria);
    if (matches.isEmpty) return null;

    var pool = matches;
    if (criteria.excludeBookId != null && matches.length > 1) {
      final filtered =
          matches.where((b) => b.id != criteria.excludeBookId).toList();
      if (filtered.isNotEmpty) {
        pool = filtered;
      }
    }

    final rng = random ?? math.Random();
    return pool[rng.nextInt(pool.length)];
  }
}
