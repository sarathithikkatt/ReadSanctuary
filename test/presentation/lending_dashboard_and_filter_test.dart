import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/services/lending_reminder_service.dart';
import 'package:readsanctuary/domain/models/lending_status_helper.dart';
import 'package:readsanctuary/presentation/providers/filtered_library_provider.dart';
import 'package:readsanctuary/presentation/providers/library_filter_provider.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/lending_dashboard_screen.dart';

class _MockLendingReminderService extends Mock
    implements LendingReminderService {}

void main() {
  group('LendingStatusHelper Pure Dart Tests', () {
    test('Calculates daysOut, isOverdue, and sorts overdue books by urgency', () {
      const msPerDay = 86400000;
      const nowMs = 100 * msPerDay;

      const overdue10d = LendingBookRecord(
        id: 'b-over-10',
        title: 'Most Overdue',
        status: 'lent',
        borrowerName: 'Alice',
        lentAt: 80 * msPerDay, // 20d out
        remindAfterDays: 10, // due day 90 -> 10d overdue
      );
      const overdue2d = LendingBookRecord(
        id: 'b-over-2',
        title: 'Slightly Overdue',
        status: 'lent',
        borrowerName: 'Bob',
        lentAt: 84 * msPerDay, // 16d out
        remindAfterDays: 14, // due day 98 -> 2d overdue
      );
      const onTime = LendingBookRecord(
        id: 'b-ok',
        title: 'Still On Time',
        status: 'lent',
        borrowerName: 'Carol',
        lentAt: 95 * msPerDay, // 5d out
        remindAfterDays: 14, // due day 109 -> 9d remaining
      );
      const nonLent = LendingBookRecord(
        id: 'b-read',
        title: 'Not Lent',
        status: 'reading',
        lentAt: 10 * msPerDay,
        remindAfterDays: 5,
      );

      final summary = LendingStatusHelper.summarize(
        [onTime, nonLent, overdue2d, overdue10d],
        nowMs: nowMs,
      );

      expect(summary.totalLent, 3);
      expect(summary.overdueCount, 2);
      expect(
        summary.items.map((i) => i.book.id).toList(),
        ['b-over-10', 'b-over-2', 'b-ok'],
      );
      expect(summary.items.first.daysOverdue, 10);
      expect(summary.items.last.daysUntilDue, 9);
    });
  });

  group('Lending Dashboard & Overdue Filter Integration Tests', () {
    testWidgets(
        'Overdue filter isolates overdue books and Mark Returned clears lending metadata without overflow at 2.0x text scale',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async => db.close());

      final mockReminder = _MockLendingReminderService();
      when(() => mockReminder.cancelReminder(any()))
          .thenAnswer((_) async {});

      final now = DateTime.now().millisecondsSinceEpoch;
      const msPerDay = 86400000;

      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'lent-overdue',
          title: 'The Way of Kings',
          subtitle: const Value('Jordan'),
          authors: jsonEncode(['Brandon Sanderson']),
          status: 'lent',
          lentAt: Value(now - 20 * msPerDay),
          remindAfterDays: const Value(7),
          spineColorHex: 0xFF223344,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'lent-ok',
          title: 'Good Omens',
          subtitle: const Value('Sam'),
          authors: jsonEncode(['Terry Pratchett']),
          status: 'lent',
          lentAt: Value(now - 2 * msPerDay),
          remindAfterDays: const Value(21),
          spineColorHex: 0xFF334455,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          lendingReminderServiceProvider.overrideWithValue(mockReminder),
        ],
      );
      addTearDown(container.dispose);

      // Verify overdue filter via filteredBooksProvider
      container.read(libraryFilterProvider.notifier).setOverdueLentOnly(true);
      final filtered = await container.read(filteredBooksProvider.future);
      expect(filtered.map((b) => b.id).toList(), ['lent-overdue']);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(2.0)),
              child: LendingDashboardScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('The Way of Kings'), findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.text('Lent to: Sam'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Good Omens'), findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.text('Lent to: Jordan'),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Overdue'), findsWidgets);

      // Trigger Mark Returned on the first card (overdue sorted first)
      await tester.ensureVisible(find.text('Mark Returned').first);
      await tester.tap(find.text('Mark Returned').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Want to Read (TBR)'));
      await tester.pumpAndSettle();

      final updated = await db.bookDao.getBookById('lent-overdue');
      expect(updated!.status, 'tbr');
      expect(updated.lentAt, isNull);
      expect(updated.remindAfterDays, isNull);
      verify(() => mockReminder.cancelReminder('lent-overdue')).called(1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
