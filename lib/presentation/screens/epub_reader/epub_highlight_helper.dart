import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../data/local/database.dart';

/// Matched highlight segment inside a single paragraph.
class HighlightSegment {
  final int start;
  final int end;
  final BookNote note;

  const HighlightSegment({
    required this.start,
    required this.end,
    required this.note,
  });
}

/// Pure helpers for locating EPUB highlight coordinates and building rich
/// interactive `TextSpan` trees for saved quotes.
abstract final class EpubHighlightHelper {
  static const String colorAmber = 'amber';
  static const String colorMint = 'mint';

  /// Finds the 0-based paragraph index containing [selectedText], searching
  /// near [hintIndex] first so repeated short phrases match the visible region.
  static int? resolveParagraphIndex({
    required List<String> paragraphs,
    required String selectedText,
    int hintIndex = 0,
  }) {
    final needle = selectedText.trim();
    if (needle.isEmpty || paragraphs.isEmpty) return null;

    final clampedHint = hintIndex.clamp(0, paragraphs.length - 1);
    for (int offset = 0; offset < paragraphs.length; offset++) {
      final forward = clampedHint + offset;
      if (forward < paragraphs.length && paragraphs[forward].contains(needle)) {
        return forward;
      }
      if (offset > 0) {
        final backward = clampedHint - offset;
        if (backward >= 0 && paragraphs[backward].contains(needle)) {
          return backward;
        }
      }
    }

    // Fallback when SelectionArea includes newline across trimmed whitespace
    final normalizedNeedle = needle.replaceAll(RegExp(r'\s+'), ' ');
    for (int i = 0; i < paragraphs.length; i++) {
      final normPara = paragraphs[i].replaceAll(RegExp(r'\s+'), ' ');
      if (normPara.contains(normalizedNeedle)) return i;
    }
    return null;
  }

  /// Resolves visual background highlight color for [colorId].
  static Color backgroundColorFor(String? colorId, {required bool isDark}) {
    if (colorId == colorMint) {
      return isDark ? const Color(0x5910B981) : const Color(0x6634D399);
    }
    return isDark ? const Color(0x59D97706) : const Color(0x70FBBF24);
  }

  /// Computes sorted, non-overlapping [HighlightSegment]s for [paragraphIndex]
  /// in [paragraphText].
  static List<HighlightSegment> findSegments({
    required String paragraphText,
    required List<BookNote> chapterQuotes,
    required int paragraphIndex,
  }) {
    if (paragraphText.isEmpty || chapterQuotes.isEmpty) return const [];

    final rawSegments = <HighlightSegment>[];
    for (final note in chapterQuotes) {
      if (note.noteType.toLowerCase() != 'quote') continue;
      if (note.paragraphIndex != null &&
          note.paragraphIndex != paragraphIndex) {
        continue;
      }

      final needle = note.content.trim();
      if (needle.isEmpty) continue;

      final matchIdx = paragraphText.indexOf(needle);
      if (matchIdx >= 0) {
        rawSegments.add(
          HighlightSegment(
            start: matchIdx,
            end: matchIdx + needle.length,
            note: note,
          ),
        );
      } else if (note.paragraphIndex == paragraphIndex) {
        // Coordinate matches even if whitespace normalized slightly
        rawSegments.add(
          HighlightSegment(
            start: 0,
            end: paragraphText.length,
            note: note,
          ),
        );
      }
    }

    if (rawSegments.isEmpty) return const [];
    rawSegments.sort((a, b) => a.start.compareTo(b.start));

    final nonOverlapping = <HighlightSegment>[];
    int cursor = 0;
    for (final seg in rawSegments) {
      final start = seg.start < cursor ? cursor : seg.start;
      if (start < seg.end) {
        nonOverlapping.add(
          HighlightSegment(start: start, end: seg.end, note: seg.note),
        );
        cursor = seg.end;
      }
    }
    return nonOverlapping;
  }

  /// Builds an [InlineSpan] for [paragraphText], highlighting saved [segments]
  /// and attaching tap recognizers so users can view or edit annotations.
  static TextSpan buildParagraphSpan({
    required String paragraphText,
    required TextStyle baseStyle,
    required List<HighlightSegment> segments,
    required bool isDark,
    required void Function(BookNote note) onTapHighlight,
    List<TapGestureRecognizer>? createdRecognizers,
  }) {
    if (segments.isEmpty) {
      return TextSpan(text: paragraphText, style: baseStyle);
    }

    final children = <InlineSpan>[];
    int cursor = 0;

    for (final seg in segments) {
      if (seg.start > cursor) {
        children.add(
          TextSpan(text: paragraphText.substring(cursor, seg.start)),
        );
      }
      final recognizer = TapGestureRecognizer()
        ..onTap = () => onTapHighlight(seg.note);
      createdRecognizers?.add(recognizer);

      children.add(
        TextSpan(
          text: paragraphText.substring(seg.start, seg.end),
          recognizer: recognizer,
          style: TextStyle(
            backgroundColor: backgroundColorFor(
              seg.note.highlightColor,
              isDark: isDark,
            ),
            decoration: seg.note.annotation != null &&
                    seg.note.annotation!.trim().isNotEmpty
                ? TextDecoration.underline
                : null,
            decorationStyle: TextDecorationStyle.dotted,
          ),
        ),
      );
      cursor = seg.end;
    }

    if (cursor < paragraphText.length) {
      children.add(TextSpan(text: paragraphText.substring(cursor)));
    }

    return TextSpan(style: baseStyle, children: children);
  }
}
