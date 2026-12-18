import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/local/stress_seed.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/bookshelf_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Large-library integration benchmark (`flutter drive --profile`).
///
/// Seeds 2,000 books, 50 shelves, and 5,000 notes, measures FTS5 search latency
/// (target `< 50 ms`), and profiles scrolling frame timings across [BookshelfScreen]
/// and [LibraryGridView] (target `< 16 ms` average build/raster time).
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Large-library (2,000 books / 50 shelves / 5,000 notes) FTS5 & scroll perf',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase(NativeDatabase.memory());
      await db.customSelect('SELECT 1').get();

      try {
        final summary = await LargeLibrarySeeder.seed(db);
        expect(summary.bookCount, 2000);
        expect(summary.shelfCount, 50);
        expect(summary.noteCount, 5000);

        // Warm up FTS5 index once, then measure representative prefix queries.
        await db.bookDao.searchBooksFts('Quantum');
        final queries = ['Obsidian', 'Observatory', 'parallax', 'Le Guin'];
        final ftsLatenciesMs = <double>[];
        for (final q in queries) {
          final sw = Stopwatch()..start();
          final results = await db.bookDao.searchBooksFts(q);
          sw.stop();
          expect(results, isNotEmpty, reason: 'Expected FTS5 match for "$q"');
          ftsLatenciesMs.add(sw.elapsedMicroseconds / 1000.0);
        }

        final avgFtsMs =
            ftsLatenciesMs.reduce((a, b) => a + b) / ftsLatenciesMs.length;
        debugPrint(
          'Large-library FTS5 avg latency: ${avgFtsMs.toStringAsFixed(2)} ms '
          '(samples: ${ftsLatenciesMs.map((e) => e.toStringAsFixed(2)).join(', ')})',
        );
        expect(
          avgFtsMs,
          lessThan(50.0),
          reason: 'Average FTS5 query latency must stay under 50 ms',
        );

        final capturedTimings = <FrameTiming>[];
        void onTimings(List<FrameTiming> timings) {
          capturedTimings.addAll(timings);
        }

        SchedulerBinding.instance.addTimingsCallback(onTimings);

        try {
          await binding.traceAction(() async {
            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  appDatabaseProvider.overrideWithValue(db),
                ],
                child: const MaterialApp(
                  home: BookshelfScreen(),
                ),
              ),
            );
            await tester.pump(const Duration(milliseconds: 300));

            // Scroll through the 50 wooden shelves vertically.
            final shelfScrollable = find.byType(Scrollable).first;
            for (int i = 0; i < 6; i++) {
              await tester.fling(shelfScrollable, const Offset(0, -650), 1800);
              await tester.pump(const Duration(milliseconds: 120));
            }

            // Switch to LibraryGridView via toolbar toggle and scroll 2,000 books.
            final gridToggle = find.byIcon(Icons.grid_view_outlined);
            if (gridToggle.evaluate().isNotEmpty) {
              await tester.tap(gridToggle.first);
              await tester.pump(const Duration(milliseconds: 250));
              final gridScrollable = find.byType(Scrollable).last;
              for (int i = 0; i < 8; i++) {
                await tester.fling(gridScrollable, const Offset(0, -700), 2000);
                await tester.pump(const Duration(milliseconds: 100));
              }
            }
          }, reportKey: 'large_library_scrolling_timeline');
        } finally {
          SchedulerBinding.instance.removeTimingsCallback(onTimings);
        }

        if (capturedTimings.isNotEmpty) {
          final avgBuildMs = capturedTimings
                  .map((t) => t.buildDuration.inMicroseconds / 1000.0)
                  .reduce((a, b) => a + b) /
              capturedTimings.length;
          final avgRasterMs = capturedTimings
                  .map((t) => t.rasterDuration.inMicroseconds / 1000.0)
                  .reduce((a, b) => a + b) /
              capturedTimings.length;
          debugPrint(
            'Captured ${capturedTimings.length} frames — '
            'avg build: ${avgBuildMs.toStringAsFixed(2)} ms, '
            'avg raster: ${avgRasterMs.toStringAsFixed(2)} ms',
          );
          expect(avgBuildMs, lessThan(16.0));
          expect(avgRasterMs, lessThan(16.0));
        }

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 50));
      } finally {
        unawaited(db.close());
      }
    },
  );
}
