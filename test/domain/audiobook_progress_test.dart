import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/domain/entities/book_entity.dart';
import 'package:readsanctuary/domain/models/audiobook_progress.dart';

void main() {
  group('AudiobookProgress Domain Calculations', () {
    test(
        'calculates percentage and ratio from listenedDurationMinutes / totalDurationMinutes',
        () {
      expect(
        AudiobookProgress.calculateRatio(
          listenedDurationMinutes: 150,
          totalDurationMinutes: 600,
        ),
        closeTo(0.25, 0.0001),
      );
      expect(
        AudiobookProgress.calculatePercent(
          listenedDurationMinutes: 150,
          totalDurationMinutes: 600,
        ),
        25,
      );
    });

    test('handles 0 or null totalDurationMinutes without division by zero', () {
      expect(
        AudiobookProgress.calculateRatio(
          listenedDurationMinutes: 45,
          totalDurationMinutes: 0,
        ),
        0.0,
      );
      expect(
        AudiobookProgress.calculatePercent(
          listenedDurationMinutes: 45,
          totalDurationMinutes: 0,
        ),
        0,
      );
      expect(
        AudiobookProgress.calculateRatio(
          listenedDurationMinutes: 45,
          totalDurationMinutes: null,
        ),
        0.0,
      );
    });

    test('clamps listened > total cleanly to 1.0 / 100%', () {
      expect(
        AudiobookProgress.calculateRatio(
          listenedDurationMinutes: 720,
          totalDurationMinutes: 600,
        ),
        1.0,
      );
      expect(
        AudiobookProgress.calculatePercent(
          listenedDurationMinutes: 720,
          totalDurationMinutes: 600,
        ),
        100,
      );
    });

    test('formats and parses hh:mm strings accurately', () {
      expect(AudiobookProgress.formatHhMm(0), '00:00');
      expect(AudiobookProgress.formatHhMm(95), '01:35');
      expect(AudiobookProgress.formatHhMm(615), '10:15');
      expect(AudiobookProgress.parseHhMm('08:30'), 510);
      expect(AudiobookProgress.parseHhMm('120'), 120);
      expect(AudiobookProgress.parseHhMm('invalid'), isNull);
    });

    test('BookEntity.progress uses duration minutes for audiobook format', () {
      const audioBook = BookEntity(
        id: 'ab-1',
        title: 'Project Hail Mary',
        format: 'audiobook',
        status: 'reading',
        pageCount: 496,
        lastReadPage: 1,
        totalDurationMinutes: 970,
        listenedDurationMinutes: 485,
        spineColorHex: 0xFF123456,
        spineTextHex: 0xFFFFFFFF,
        createdAt: 1000,
        updatedAt: 1000,
      );
      expect(audioBook.progress, closeTo(0.5, 0.0001));
    });
  });
}
