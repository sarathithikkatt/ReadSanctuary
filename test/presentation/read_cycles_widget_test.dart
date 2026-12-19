import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/services/revenuecat_service.dart';
import 'package:readsanctuary/presentation/screens/book_detail/book_detail_screen.dart';
import 'package:readsanctuary/presentation/screens/stats/widgets/yearly_goal_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await db.close();
  });

  group('Reread Cycles UI & YearlyGoalCard Integration', () {
    testWidgets(
        'Start Reread archives initial finish into ReadCycles without erasing finishedAt',
        (tester) async {
      final originalFinish = DateTime(2025, 3, 14).millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'reread-book-1',
          title: 'Piranesi',
          authors: jsonEncode(['Susanna Clarke']),
          pageCount: const Value(245),
          status: 'finished',
          finishedAt: Value(originalFinish),
          lastReadPage: const Value(245),
          rating: const Value(5.0),
          spineColorHex: 0xFF1F4E5F,
          spineTextHex: 0xFFFFFFFF,
          createdAt: originalFinish - 86400000,
          updatedAt: originalFinish,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            isProUserProvider.overrideWith((_) => ProUserNotifier()),
          ],
          child: const MaterialApp(
            home: BookDetailScreen(bookId: 'reread-book-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final startRereadBtn = find.text('Start Reread');
      await tester.scrollUntilVisible(
        startRereadBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(startRereadBtn, findsOneWidget);

      await tester.tap(startRereadBtn);
      await tester.pumpAndSettle();
      // Confirm dialog
      await tester.tap(find.widgetWithText(ElevatedButton, 'Start Reread'));
      await tester.pumpAndSettle();

      final updatedBook = await db.bookDao.getBookById('reread-book-1');
      expect(updatedBook?.status, 'reading');
      expect(updatedBook?.lastReadPage, 1);
      expect(updatedBook?.finishedAt, originalFinish);

      final cycles = await db.sessionDao.getReadCyclesForBook('reread-book-1');
      expect(cycles.length, 1);
      expect(cycles.single.cycleNumber, 1);
      expect(cycles.single.finishedAt, originalFinish);
      expect(find.textContaining('Read #1'), findsOneWidget);

      // Clean teardown
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('YearlyGoalCard counts reread cycles finished in current year',
        (tester) async {
      final nowYear = DateTime.now().year;
      final lastYearMs = DateTime(nowYear - 1, 5, 10).millisecondsSinceEpoch;
      final thisYearMs = DateTime(nowYear, 6, 15).millisecondsSinceEpoch;

      final book = Book(
        id: 'yg-book-1',
        title: 'Dune',
        authors: '["Frank Herbert"]',
        pageCount: 658,
        format: 'hardcover',
        status: 'finished',
        finishedAt: lastYearMs,
        lastReadPage: 658,
        spineColorHex: 0xFF6B1D2F,
        spineTextHex: 0xFFFFFFFF,
        createdAt: lastYearMs - 10000,
        updatedAt: thisYearMs,
      );

      final rereadCycle = ReadCycle(
        id: 'rc-2',
        bookId: 'yg-book-1',
        cycleNumber: 2,
        finishedAt: thisYearMs,
        createdAt: thisYearMs,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: YearlyGoalCard(
              books: [book],
              readCycles: [rereadCycle],
              yearlyGoal: 10,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 / 10 books'), findsOneWidget);
    });
  });
}
