import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/domain/entities/read_cycle_entity.dart';
import 'package:readsanctuary/domain/entities/reading_challenge_entity.dart';
import 'package:readsanctuary/domain/models/reading_challenge_progress.dart';
import 'package:readsanctuary/domain/models/tbr_roulette.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/dialogs/tbr_roulette_sheet.dart';
import 'package:readsanctuary/presentation/screens/stats/widgets/custom_challenges_section.dart';

void main() {
  group('TbrRouletteHelper Pure Dart Tests', () {
    const candidates = [
      TbrCandidateBook(
        id: '1',
        title: 'Cozy Tea Shop Mystery',
        authors: ['A. Cozy'],
        pageCount: 210,
        format: 'paperback',
        status: 'tbr',
        description: 'A gentle heartwarming cozy village whodunit',
        shelfIds: {'s1'},
      ),
      TbrCandidateBook(
        id: '2',
        title: 'Galaxy Empire Saga',
        authors: ['B. Stars'],
        pageCount: 720,
        format: 'hardcover',
        status: 'tbr',
        description: 'Epic space sci-fi battle across planets',
        shelfIds: {'s2'},
      ),
      TbrCandidateBook(
        id: '3',
        title: 'Audio Cosmos',
        authors: ['C. Voice'],
        pageCount: 300,
        format: 'audiobook',
        status: 'tbr',
        description: 'Space exploration audiobook',
        shelfIds: {'s2'},
      ),
      TbrCandidateBook(
        id: '4',
        title: 'Already Reading Book',
        authors: ['D. Reader'],
        pageCount: 190,
        format: 'ebook',
        status: 'reading',
        description: 'Cozy read already started',
        shelfIds: {'s1'},
      ),
    ];

    test(
        'Filters exclusively status=tbr by format, length bracket, mood, and shelf',
        () {
      final cozyPhysical = TbrRouletteHelper.filterCandidates(
        candidates,
        const TbrRouletteCriteria(
          format: 'physical',
          lengthBucket: TbrLengthBucket.short,
          mood: 'Cozy',
          shelfId: 's1',
        ),
      );
      expect(cozyPhysical.map((c) => c.id), ['1']);

      final epicSciFi = TbrRouletteHelper.filterCandidates(
        candidates,
        const TbrRouletteCriteria(
          lengthBucket: TbrLengthBucket.epic,
          mood: 'Sci-Fi / Fantasy',
        ),
      );
      expect(epicSciFi.map((c) => c.id), ['2']);
    });

    test('pickNext avoids excludeBookId when multiple matches exist', () {
      final picked = TbrRouletteHelper.pickNext(
        candidates,
        const TbrRouletteCriteria(excludeBookId: '1'),
        random: math.Random(1),
      );
      expect(picked, isNotNull);
      expect(picked!.id, isNot('1'));
      expect(picked.status, 'tbr');
    });
  });

  group('ReadingChallengeProgressHelper Pure Dart Tests', () {
    test('Evaluates books, pages, and minutes challenges with format filters',
        () {
      const challengeBooks = ReadingChallengeEntity(
        id: 'c-books',
        title: '5 Physical Books',
        metricType: 'books',
        targetValue: 5,
        startDateMs: 1000,
        endDateMs: 5000,
        filterFormat: 'physical',
        createdAt: 1000,
        updatedAt: 1000,
      );

      const books = [
        ChallengeBookRecord(
          id: 'b1',
          format: 'paperback',
          status: 'finished',
          finishedAt: 2000,
          updatedAt: 2000,
        ),
        ChallengeBookRecord(
          id: 'b2',
          format: 'ebook',
          status: 'finished',
          finishedAt: 2500,
          updatedAt: 2500,
        ),
      ];

      final cycles = [
        const ReadCycleEntity(
          id: 'rc1',
          bookId: 'b1',
          cycleNumber: 1,
          finishedAt: 2000,
          createdAt: 2000,
        ),
        const ReadCycleEntity(
          id: 'rc2',
          bookId: 'b1',
          cycleNumber: 2,
          finishedAt: 4000,
          createdAt: 4000,
        ),
      ];

      final booksEval = ReadingChallengeProgressHelper.evaluate(
        challenge: challengeBooks,
        books: books,
        sessions: const [],
        cycles: cycles,
      );
      expect(booksEval.currentValue,
          2); // Two cycles on b1; b2 excluded by physical filter

      const challengePages = ReadingChallengeEntity(
        id: 'c-pages',
        title: 'Read 100 Pages',
        metricType: 'pages',
        targetValue: 100,
        startDateMs: 1000,
        endDateMs: 5000,
        createdAt: 1000,
        updatedAt: 1000,
      );
      const sessions = [
        ChallengeSessionRecord(
          bookId: 'b1',
          startTime: 1500,
          durationSeconds: 1800,
          startPage: 10,
          endPage: 70,
        ),
        ChallengeSessionRecord(
          bookId: 'b2',
          startTime: 9000, // outside endDateMs
          durationSeconds: 3600,
          startPage: 1,
          endPage: 100,
        ),
      ];

      final pagesEval = ReadingChallengeProgressHelper.evaluate(
        challenge: challengePages,
        books: books,
        sessions: sessions,
        cycles: const [],
      );
      expect(pagesEval.currentValue, 60);
      expect(pagesEval.isCompleted, isFalse);

      final minChallenge = challengePages.copyWith(
        metricType: 'minutes',
        targetValue: 30,
      );
      final minEval = ReadingChallengeProgressHelper.evaluate(
        challenge: minChallenge,
        books: books,
        sessions: sessions,
        cycles: const [],
      );
      expect(minEval.currentValue, 30);
      expect(minEval.isCompleted, isTrue);
    });
  });

  group('TbrRouletteSheet & CustomChallengesSection Widget Tests', () {
    testWidgets('TbrRouletteSheet spins, displays pick, and marks book reading',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async => db.close());
      final now = DateTime.now().millisecondsSinceEpoch;

      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'tbr-1',
          title: 'The Goblin Emperor',
          authors: jsonEncode(['Katherine Addison']),
          status: 'tbr',
          pageCount: const Value(448),
          spineColorHex: 0xFF334455,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const MaterialApp(
            home: Scaffold(body: TbrRouletteSheet()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 TBR match'), findsOneWidget);
      await tester.ensureVisible(find.text('Pick From My TBR'));
      await tester.tap(find.text('Pick From My TBR'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('The Goblin Emperor').first);
      expect(find.text('The Goblin Emperor'), findsAtLeastNWidgets(1));
      await tester.ensureVisible(find.text('Start Reading'));
      await tester.tap(find.text('Start Reading'));
      await tester.pumpAndSettle();

      final updated = await db.bookDao.getBookById('tbr-1');
      expect(updated?.status, 'reading');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
        'CustomChallengesSection creates preset challenge and renders progress',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async => db.close());
      final now = DateTime.now().millisecondsSinceEpoch;

      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'fin-1',
          title: 'Piranesi',
          authors: jsonEncode(['Susanna Clarke']),
          status: 'finished',
          finishedAt: Value(now),
          spineColorHex: 0xFF334455,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: StreamBuilder<List<Book>>(
            stream: db.bookDao.watchAllBooks(),
            builder: (_, snap) => MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: CustomChallengesSection(
                    books: snap.data ?? const [],
                    sessions: const [],
                    readCycles: const [],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Beat the Backlist (10 Books)'));
      await tester.pumpAndSettle();

      expect(find.text('Beat the Backlist'), findsOneWidget);
      expect(find.text('1 / 10 books'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
