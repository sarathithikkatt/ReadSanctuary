import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/services/revenuecat_service.dart';
import 'package:readsanctuary/presentation/screens/book_detail/book_detail_screen.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/bookshelf_screen.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/book_spine_25d_widget.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/interactive_3d_book_viewer.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/library_grid_view.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/shelf_prop_widget.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/diagnostic_logs_screen.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/dialogs/pro_paywall_sheet.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/settings_backup_screen.dart';
import 'package:readsanctuary/presentation/screens/stats/stats_screen.dart';
import 'package:readsanctuary/presentation/screens/timer/reading_timer_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Book _sampleBook({
  String id = 'a11y-book-1',
  String title = 'Dune',
  String format = 'hardcover',
  String status = 'reading',
}) {
  return Book(
    id: id,
    title: title,
    authors: '["Frank Herbert"]',
    isbn13: '9780441172719',
    pageCount: 658,
    format: format,
    status: status,
    rating: 4.5,
    description: 'Paul Atreides arrives on Arrakis.',
    lastReadPage: 210,
    seriesName: 'Dune Chronicles',
    seriesIndex: 1.0,
    spineColorHex: 0xFF6B1D2F,
    spineTextHex: 0xFFFFFFFF,
    createdAt: 1700000000000,
    updatedAt: 1700000000000,
  );
}

Future<void> _pumpFrames(WidgetTester tester, {int count = 6}) async {
  for (int i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _disposeTreeCleanly(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await _pumpFrames(tester, count: 4);
}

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

  group('Semantics Labels & Hints Audit', () {
    testWidgets(
        'BookSpine25DWidget exposes semantic label, hint, and button role',
        (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: BookSpine25DWidget(
                  id: 'spine-1',
                  title: 'Dune',
                  authors: const ['Frank Herbert'],
                  pageCount: 658,
                  format: 'hardcover',
                  spineColorHex: 0xFF6B1D2F,
                  spineTextHex: 0xFFFFFFFF,
                  onTap: () {},
                  onLongPress: () {},
                ),
              ),
            ),
          ),
        );
        await _pumpFrames(tester);

        final node = tester.getSemantics(find.byType(BookSpine25DWidget));
        expect(node.label, contains('Dune by Frank Herbert'));
        expect(node.label, contains('hardcover'));
        expect(node.label, contains('658 pages'));
        expect(node.hint, contains('inspect in 3D'));
        expect(node.hint, contains('shelf options'));
        expect(node.hasFlag(SemanticsFlag.isButton), isTrue);

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        handle.dispose();
      }
    });

    testWidgets(
        'ShelfPropWidget exposes semantic labels & hints for props and spacers',
        (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShelfPropWidget(
                      propAssetId: 'plant_monstera',
                      onTap: () {},
                      onLongPress: () {},
                    ),
                    const SizedBox(width: 16),
                    ShelfPropWidget(
                      propAssetId: 'gap',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await _pumpFrames(tester);

        final propNode =
            tester.getSemantics(find.byType(ShelfPropWidget).first);
        expect(propNode.label, 'Potted Monstera Deliciosa');
        expect(propNode.hint, contains('customize or remove'));
        expect(propNode.hasFlag(SemanticsFlag.isButton), isTrue);

        final gapNode = tester.getSemantics(find.byType(ShelfPropWidget).last);
        expect(gapNode.label, 'Shelf spacer');

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        handle.dispose();
      }
    });

    testWidgets(
        'Interactive3dBookViewer exposes Semantics and meets accessibility guidelines',
        (tester) async {
      final handle = tester.ensureSemantics();
      try {
        final book = _sampleBook();
        await tester.pumpWidget(
          MaterialApp(
            home: Interactive3dBookViewer(book: book),
          ),
        );
        await _pumpFrames(tester);

        expect(
          find.bySemanticsLabel(
              RegExp('Interactive 3D view of Dune by Frank Herbert')),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('Front Cover camera angle'),
          findsOneWidget,
        );

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        await _disposeTreeCleanly(tester);
        handle.dispose();
      }
    });

    testWidgets(
        'Primary screens meet labeledTapTargetGuideline and textContrastGuideline',
        (tester) async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'a11y-db-1',
          title: 'Piranesi',
          authors: jsonEncode(['Susanna Clarke']),
          status: 'finished',
          pageCount: const Value(245),
          lastReadPage: const Value(245),
          rating: const Value(5.0),
          spineColorHex: 0xFF1F4E5F,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final shelves = await db.shelfDao.getAllShelves();
      final shelfId = shelves.first.id;
      await db.shelfDao.insertShelfItem(
        ShelfItemsCompanion.insert(
          id: 'a11y-item-1',
          shelfId: shelfId,
          itemType: 'book',
          bookId: const Value('a11y-db-1'),
          positionIndex: 0,
        ),
      );

      final handle = tester.ensureSemantics();
      try {
        // 1. BookshelfScreen
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('a11y-bookshelf'),
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
            ],
            child: const MaterialApp(home: BookshelfScreen()),
          ),
        );
        await _pumpFrames(tester);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        // 2. SettingsBackupScreen
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('a11y-settings'),
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              isProUserProvider
                  .overrideWith((_) => ProUserNotifier(initialPro: false)),
            ],
            child: const MaterialApp(home: SettingsBackupScreen()),
          ),
        );
        await _pumpFrames(tester);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        // 3. StatsScreen
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('a11y-stats'),
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              isProUserProvider
                  .overrideWith((_) => ProUserNotifier(initialPro: true)),
            ],
            child: const MaterialApp(home: StatsScreen()),
          ),
        );
        await _pumpFrames(tester);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        await _disposeTreeCleanly(tester);
        handle.dispose();
      }
    });
  });

  group('Dynamic Type 2.0x Overflow Audit', () {
    Future<void> pumpAtTextScale2x(
      WidgetTester tester,
      Widget child, {
      Book? seedBook,
    }) async {
      if (seedBook != null) {
        await db.bookDao.insertBook(seedBook.toCompanion(false));
        final shelves = await db.shelfDao.getAllShelves();
        await db.shelfDao.insertShelfItem(
          ShelfItemsCompanion.insert(
            id: 'scale2x-item-${seedBook.id}',
            shelfId: shelves.first.id,
            itemType: 'book',
            bookId: Value(seedBook.id),
            positionIndex: 0,
          ),
        );
      }

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details);
      try {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              isProUserProvider
                  .overrideWith((_) => ProUserNotifier(initialPro: true)),
            ],
            child: MaterialApp(
              builder: (context, inner) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(2.0),
                ),
                child: inner!,
              ),
              home: child,
            ),
          ),
        );
        await _pumpFrames(tester);
      } finally {
        FlutterError.onError = oldHandler;
      }
      expect(
        errors.map((e) => e.toString()).join('\n---\n'),
        isEmpty,
      );
      await _disposeTreeCleanly(tester);
    }

    testWidgets('BookshelfScreen renders at 2.0x text scale without overflow',
        (tester) async {
      await pumpAtTextScale2x(tester, const BookshelfScreen(),
          seedBook: _sampleBook(id: 's2x-1'));
    });

    testWidgets(
        'BookshelfScreen empty onboarding renders at 2.0x text scale without overflow',
        (tester) async {
      await pumpAtTextScale2x(tester, const BookshelfScreen());
    });

    testWidgets('LibraryGridView renders at 2.0x text scale without overflow',
        (tester) async {
      final book = _sampleBook(id: 's2x-2');
      await pumpAtTextScale2x(
        tester,
        Scaffold(body: LibraryGridView(books: [book], isGridView: true)),
      );
    });

    testWidgets('BookDetailScreen renders at 2.0x text scale without overflow',
        (tester) async {
      final book = _sampleBook(id: 's2x-3');
      await pumpAtTextScale2x(tester, BookDetailScreen(bookId: book.id),
          seedBook: book);
    });

    testWidgets('StatsScreen renders at 2.0x text scale without overflow',
        (tester) async {
      await pumpAtTextScale2x(tester, const StatsScreen(),
          seedBook: _sampleBook(id: 's2x-4'));
    });

    testWidgets(
        'SettingsBackupScreen renders at 2.0x text scale without overflow',
        (tester) async {
      await pumpAtTextScale2x(tester, const SettingsBackupScreen());
    });

    testWidgets(
        'ReadingTimerScreen renders at 2.0x text scale without overflow',
        (tester) async {
      final book = _sampleBook(id: 's2x-5');
      await pumpAtTextScale2x(tester, ReadingTimerScreen(book: book),
          seedBook: book);
    });

    testWidgets(
        'Interactive3dBookViewer renders at 2.0x text scale without overflow',
        (tester) async {
      final book = _sampleBook(id: 's2x-6');
      await pumpAtTextScale2x(tester, Interactive3dBookViewer(book: book));
    });

    testWidgets(
        'DiagnosticLogsScreen renders at 2.0x text scale without overflow',
        (tester) async {
      await pumpAtTextScale2x(tester, const DiagnosticLogsScreen());
    });

    testWidgets('ProPaywallSheet renders at 2.0x text scale without overflow',
        (tester) async {
      await pumpAtTextScale2x(
        tester,
        const Scaffold(
          body: ProPaywallSheet(
            featureName: 'Google Drive Sync',
            debugModeOverride: false,
          ),
        ),
      );
    });
  });
}
