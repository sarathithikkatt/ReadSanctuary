import 'package:flutter/widgets.dart';

import '../../../data/local/database.dart';

/// Pure helpers for persisting and restoring EPUB chapter + paragraph positions.
abstract final class EpubProgressHelper {
  /// Restores 0-based chapter index and 0-based paragraph index from [book].
  static ({int chapterIndex, int paragraphIndex}) restorePosition(Book book) {
    final chapterIndex = book.lastReadPage > 0 ? book.lastReadPage - 1 : 0;
    final rawParagraph = book.lastReadParagraphIndex ?? 0;
    final paragraphIndex = rawParagraph < 0 ? 0 : rawParagraph;
    return (chapterIndex: chapterIndex, paragraphIndex: paragraphIndex);
  }

  /// Persists the current 0-based [chapterIndex] (1-based `lastReadPage`) and
  /// 0-based [paragraphIndex] (`lastReadParagraphIndex`) via [bookDao].
  static Future<void> persistPosition(
    BookDao bookDao, {
    required String bookId,
    required int chapterIndex,
    required int paragraphIndex,
  }) {
    return bookDao.updateBookEpubProgress(
      bookId,
      chapterNumber: chapterIndex + 1,
      paragraphIndex: paragraphIndex < 0 ? 0 : paragraphIndex,
    );
  }

  /// Finds the top-most visible paragraph index from laid-out [paragraphKeys]
  /// relative to [viewportTopY].
  static int computeTopVisibleParagraphIndex({
    required Map<int, GlobalKey> paragraphKeys,
    required double viewportTopY,
    int fallbackIndex = 0,
  }) {
    final sortedKeys = paragraphKeys.keys.toList()..sort();
    for (final idx in sortedKeys) {
      final ctx = paragraphKeys[idx]?.currentContext;
      if (ctx == null) continue;
      final ro = ctx.findRenderObject();
      if (ro is RenderBox && ro.hasSize) {
        final topLeft = ro.localToGlobal(Offset.zero);
        final bottomY = topLeft.dy + ro.size.height;
        if (bottomY > viewportTopY + 4.0) {
          return idx;
        }
      }
    }
    return fallbackIndex;
  }
}
