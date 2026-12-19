import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/remote/book_lookup_service.dart';
import 'package:readsanctuary/data/remote/free_book_service.dart';
import 'package:readsanctuary/presentation/screens/book_search/book_search_screen.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/bookshelf_screen.dart';
import 'package:readsanctuary/presentation/screens/scanner/barcode_scanner_screen.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/settings_backup_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockFreeBookService extends Mock implements FreeBookService {}

class _MockBookLookupService extends Mock implements BookLookupService {}

void main() {
  late AppDatabase db;
  late _MockFreeBookService mockFreeBookService;
  late _MockBookLookupService mockBookLookupService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();

    mockFreeBookService = _MockFreeBookService();
    mockBookLookupService = _MockBookLookupService();

    when(() =>
            mockFreeBookService.getPopularFreeBooks(limit: any(named: 'limit')))
        .thenAnswer((_) async => []);
    when(() => mockFreeBookService.getStandardEbooksNewReleases(
        limit: any(named: 'limit'))).thenAnswer((_) async => []);
    when(() => mockFreeBookService.searchFreeBooks(any(),
        limit: any(named: 'limit'))).thenAnswer((_) async => []);
    when(() => mockBookLookupService.search(any())).thenAnswer((_) async => []);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpFrames(WidgetTester tester, {int count = 6}) async {
    for (int i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
  }

  Future<void> disposeTreeCleanlyAndFlushTimers(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFrames(tester, count: 4);
  }

  Widget buildBookshelfApp() {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        freeBookServiceProvider.overrideWithValue(mockFreeBookService),
        bookLookupServiceProvider.overrideWithValue(mockBookLookupService),
      ],
      child: const MaterialApp(
        home: BookshelfScreen(),
      ),
    );
  }

  group('First-Run Onboarding Flow Tests', () {
    testWidgets(
        'shows 3 onboarding CTAs when BookDao is empty and disappears once >= 1 book exists',
        (tester) async {
      await tester.pumpWidget(buildBookshelfApp());
      await pumpFrames(tester);

      // Empty library renders the 3 onboarding CTAs
      expect(
          find.byKey(const Key('first_run_onboarding_card')), findsOneWidget);
      expect(find.text('Import Goodreads/StoryGraph'), findsOneWidget);
      expect(find.text('Scan Your First Shelf'), findsOneWidget);
      expect(find.text('Browse Free Classics'), findsOneWidget);

      // Insert 1 book into DB and verify onboarding card disappears
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'onboarding-book-1',
          title: 'Pride and Prejudice',
          authors: jsonEncode(['Jane Austen']),
          status: 'reading',
          spineColorHex: 0xFF6B1D2F,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await pumpFrames(tester);

      expect(find.byKey(const Key('first_run_onboarding_card')), findsNothing);
      expect(find.text('Import Goodreads/StoryGraph'), findsNothing);
      expect(find.text('Scan Your First Shelf'), findsNothing);
      expect(find.text('Browse Free Classics'), findsNothing);

      await disposeTreeCleanlyAndFlushTimers(tester);
    });

    testWidgets('each onboarding CTA navigates to its destination screen',
        (tester) async {
      await tester.pumpWidget(buildBookshelfApp());
      await pumpFrames(tester);

      // 1. Import Goodreads/StoryGraph -> SettingsBackupScreen
      await tester.ensureVisible(find.text('Import Goodreads/StoryGraph'));
      await tester.tap(find.text('Import Goodreads/StoryGraph'));
      await pumpFrames(tester);
      expect(find.byType(SettingsBackupScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(SettingsBackupScreen))).pop();
      await pumpFrames(tester);

      // 2. Scan Your First Shelf -> BarcodeScannerScreen
      await tester.ensureVisible(find.text('Scan Your First Shelf'));
      await tester.tap(find.text('Scan Your First Shelf'));
      await pumpFrames(tester);
      expect(find.byType(BarcodeScannerScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(BarcodeScannerScreen))).pop();
      await pumpFrames(tester);

      // 3. Browse Free Classics -> BookSearchScreen (Free Only enabled)
      await tester.ensureVisible(find.text('Browse Free Classics'));
      await tester.tap(find.text('Browse Free Classics'));
      await pumpFrames(tester);
      expect(find.byType(BookSearchScreen), findsOneWidget);
      final searchWidget =
          tester.widget<BookSearchScreen>(find.byType(BookSearchScreen));
      expect(searchWidget.initialFilterFreeOnly, isTrue);

      await disposeTreeCleanlyAndFlushTimers(tester);
    });
  });
}
