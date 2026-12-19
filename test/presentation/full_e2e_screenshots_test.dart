import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:audioplayers/audioplayers.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:readsanctuary/app.dart';
import 'package:readsanctuary/core/utils/image_storage_helper.dart';
import 'package:readsanctuary/data/backup/backup_diff_preview.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/remote/book_lookup_service.dart';
import 'package:readsanctuary/data/remote/free_book_service.dart';
import 'package:readsanctuary/data/remote/opds_catalog_service.dart';
import 'package:readsanctuary/data/services/audiobook_player_service.dart';
import 'package:readsanctuary/data/services/diagnostic_log_service.dart';
import 'package:readsanctuary/data/services/epub_service.dart';
import 'package:readsanctuary/domain/models/book_metadata.dart';
import 'package:readsanctuary/presentation/providers/filtered_library_provider.dart';
import 'package:readsanctuary/presentation/screens/book_detail/book_detail_screen.dart';
import 'package:readsanctuary/presentation/screens/book_detail/ocr_quote_scanner.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/dialogs/library_filter_bottom_sheet.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/dialogs/prop_selection_sheet.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/dialogs/tbr_roulette_sheet.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/lending_dashboard_screen.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/interactive_3d_book_viewer.dart';
import 'package:readsanctuary/presentation/screens/epub_reader/epub_reader_screen.dart';
import 'package:readsanctuary/presentation/screens/opds_browser/opds_browser_screen.dart';
import 'package:readsanctuary/presentation/screens/pdf_reader/pdf_reader_screen.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/diagnostic_logs_screen.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/dialogs/pro_paywall_sheet.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/dialogs/rsbk_conflict_review_sheet.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/widgets/pro_status_banner.dart';
import 'package:readsanctuary/presentation/screens/spine_cropper/spine_cropper_screen.dart';
import 'package:readsanctuary/presentation/screens/stats/widgets/monthly_wrap_up_card.dart';
import 'package:readsanctuary/presentation/screens/timer/dialogs/log_manual_session_dialog.dart';
import 'package:readsanctuary/presentation/screens/timer/reading_timer_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mobile_scanner/src/mobile_scanner_view_attributes.dart';
import 'package:mobile_scanner/src/objects/start_options.dart';

class FakeAudioPlayer extends Fake implements AudioPlayer {
  @override
  Stream<Duration> get onPositionChanged => const Stream.empty();

  @override
  Stream<Duration> get onDurationChanged => const Stream.empty();

  @override
  Stream<PlayerState> get onPlayerStateChanged => const Stream.empty();

  @override
  Stream<void> get onPlayerComplete => const Stream.empty();

  @override
  Future<void> setSourceDeviceFile(String path, {String? mimeType}) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> setPlaybackRate(double playbackRate) async {}

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async {}

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

class FakeMobileScannerPlatform extends MobileScannerPlatform {
  @override
  Stream<BarcodeCapture?> get barcodesStream => const Stream.empty();

  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();

  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();

  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async {
    return const MobileScannerViewAttributes(
      currentTorchMode: TorchState.off,
      numberOfCameras: 2,
      size: Size(1920, 1080),
    );
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> toggleTorch() async {}

  @override
  Future<void> updateScanWindow(Rect? window) async {}

  @override
  Widget buildCameraView() => const ColoredBox(color: Colors.black);

  @override
  Future<void> dispose() async {}
}

class FakeFreeBookService extends Fake implements FreeBookService {
  @override
  Future<List<BookMetadata>> searchFreeBooks(String query,
      {int limit = 20}) async {
    return [
      const BookMetadata(
        title: 'Frankenstein',
        authors: ['Mary Shelley'],
        pageCount: 280,
        publishYear: '1818',
        description:
            'The classic gothic horror novel of Victor Frankenstein and his creature.',
        freePdfUrl: 'https://example.com/frankenstein.pdf',
        source: 'Project Gutenberg',
      ),
    ];
  }
}

class FakeBookLookupService extends Fake implements BookLookupService {
  @override
  Future<List<BookMetadata>> search(String query) async {
    return [
      const BookMetadata(
        title: 'Pride and Prejudice',
        authors: ['Jane Austen'],
        pageCount: 432,
        publishYear: '1813',
        description: 'Romantic novel by Jane Austen set in Georgian England.',
        source: 'OpenLibrary',
      ),
    ];
  }
}

class FakeEpubService extends Fake implements EpubService {
  @override
  Future<EpubBook> parseEpubBytes(List<int> bytes) async {
    return const EpubBook(
      title: 'Dune',
      author: 'Frank Herbert',
      chapters: [
        EpubChapter(
          title: 'Chapter 1: The Desert Planet',
          paragraphs: [
            'A beginning is the time for taking the most delicate care that the balances are correct.',
            'The harsh winds whispered across the great dunes of the deep desert, carrying ancient mystery.',
            'Paul looked toward the twin moons rising above the rocky outcrop, contemplating the journey ahead.'
          ],
          index: 0,
        ),
      ],
    );
  }
}

Future<void> _loadTestFonts() async {
  try {
    const fontDir =
        r'D:\Dev\Flutter\flutter\bin\cache\artifacts\material_fonts';
    final fontLoader = FontLoader('Roboto');
    for (final name in [
      'roboto-regular.ttf',
      'roboto-bold.ttf',
      'roboto-medium.ttf',
      'roboto-light.ttf',
      'roboto-black.ttf',
      'roboto-thin.ttf',
      'roboto-italic.ttf',
    ]) {
      final f = File('$fontDir\\$name');
      if (f.existsSync()) {
        fontLoader
            .addFont(f.readAsBytes().then((b) => ByteData.sublistView(b)));
      }
    }
    await fontLoader.load();

    // Load bundled OFL reader fonts (Literata & AtkinsonHyperlegible) directly for headless tests
    final fontBundles = {
      'Literata': [
        'assets/fonts/Literata-Regular.ttf',
        'assets/fonts/Literata-Bold.ttf',
        'assets/fonts/Literata-Italic.ttf',
        'assets/fonts/Literata-BoldItalic.ttf',
      ],
      'AtkinsonHyperlegible': [
        'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
        'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
        'assets/fonts/AtkinsonHyperlegible-Italic.ttf',
        'assets/fonts/AtkinsonHyperlegible-BoldItalic.ttf',
      ],
    };
    for (final entry in fontBundles.entries) {
      final loader = FontLoader(entry.key);
      bool addedAny = false;
      for (final assetPath in entry.value) {
        final f = File(assetPath);
        if (f.existsSync()) {
          loader.addFont(f.readAsBytes().then((b) => ByteData.sublistView(b)));
          addedAny = true;
        }
      }
      if (addedAny) await loader.load();
    }

    // Alias Serif/Georgia in headless tests to bundled Roboto so Ahem blocks are not rendered.
    for (final alias in const ['Georgia', 'serif', 'Courier', 'monospace']) {
      final aliasLoader = FontLoader(alias);
      for (final name in [
        'roboto-regular.ttf',
        'roboto-bold.ttf',
        'roboto-italic.ttf'
      ]) {
        final f = File('$fontDir\\$name');
        if (f.existsSync()) {
          aliasLoader
              .addFont(f.readAsBytes().then((b) => ByteData.sublistView(b)));
        }
      }
      await aliasLoader.load();
    }

    final iconsFile = File('$fontDir\\materialicons-regular.otf');
    if (iconsFile.existsSync()) {
      final iconLoader = FontLoader('MaterialIcons');
      iconLoader.addFont(
          iconsFile.readAsBytes().then((b) => ByteData.sublistView(b)));
      await iconLoader.load();
    }
  } catch (e) {
    debugPrint('Font load error: $e');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final String artifactDirPath = Platform.environment['ARTIFACT_DIR'] ??
      r'C:\Users\sarat\.gemini\antigravity\brain\9a6d0b0d-f9f0-4989-ac4b-d8ad08271716';

  late AppDatabase db;
  late Directory tempDir;
  late ImageStorageHelper storage;

  setUpAll(() async {
    MobileScannerPlatform.instance = FakeMobileScannerPlatform();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('google_mlkit_text_recognizer'),
      (_) async => null,
    );
    await _loadTestFonts();
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('google_mlkit_text_recognizer'),
      null,
    );
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
    tempDir = await Directory.systemTemp.createTemp('e2e_reader_test_');
    storage = ImageStorageHelper(baseDirProvider: () async => tempDir);
    final epubFile = await storage.getFile('books/dune.epub');
    await epubFile.create(recursive: true);
    await epubFile.writeAsBytes([0x50, 0x4B, 0x03, 0x04]);
    final audioFile = await storage.getFile('audiobooks/phm.mp3');
    await audioFile.create(recursive: true);
    await audioFile.writeAsBytes([0x49, 0x44, 0x33]);
  });

  tearDown(() async {
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {
      // Ignore transient Windows file lock during temp directory cleanup.
    }
  });

  Future<void> saveScreenshot(
    WidgetTester tester,
    GlobalKey repaintKey,
    String relativePath, {
    double pixelRatio = 2.0,
  }) async {
    await tester.runAsync(() async {
      final boundary = repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();

      // 1. Save to workspace directory
      try {
        final file = File(p.join('screenshots', relativePath));
        if (!file.parent.existsSync()) {
          file.parent.createSync(recursive: true);
        }
        await file.writeAsBytes(bytes);
      } catch (e) {
        // Fallback for Windows file lock (errno 1224)
        try {
          final file = File(p.join('screenshots', relativePath));
          if (file.existsSync()) {
            file.deleteSync();
          }
          await file.writeAsBytes(bytes);
        } catch (_) {}
      }

      // 2. Save to artifact directory
      try {
        final artFile =
            File(p.join(artifactDirPath, 'screenshots', relativePath));
        if (!artFile.parent.existsSync()) {
          artFile.parent.createSync(recursive: true);
        }
        await artFile.writeAsBytes(bytes);
      } catch (_) {}
    });
  }

  testWidgets('Full End-To-End Screenshot Capture across all screens and flows',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    final appKey = GlobalKey();
    final diagLogs = DiagnosticLogService(persistToDisk: false);
    await diagLogs.info('AppBoot', 'Database schema v9 verified cleanly.');
    await diagLogs.warning(
        'SyncService', 'Offline cache active; queued telemetry skipped.');

    // ---------------------------------------------------------
    // 1. BOOT APP & EMPTY BOOKSHELF (01_bookshelf_3d)
    // ---------------------------------------------------------
    await tester.pumpWidget(
      RepaintBoundary(
        key: appKey,
        child: ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            freeBookServiceProvider.overrideWithValue(FakeFreeBookService()),
            bookLookupServiceProvider
                .overrideWithValue(FakeBookLookupService()),
            imageStorageHelperProvider.overrideWithValue(storage),
            epubServiceProvider.overrideWithValue(FakeEpubService()),
            diagnosticLogServiceProvider.overrideWithValue(diagLogs),
            audiobookPlayerServiceProvider.overrideWith(
              (_) => AudiobookPlayerService(
                playerFactory: () => FakeAudioPlayer(),
              ),
            ),
          ],
          child: const ReadSanctuaryApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await saveScreenshot(tester, appKey, '01_bookshelf_3d/01_empty_shelf.png');

    // ---------------------------------------------------------
    // 2. SEED REALISTIC BOOKS, PROPS, SESSIONS, AND NOTES
    // ---------------------------------------------------------
    final now = DateTime.now().millisecondsSinceEpoch;

    // Insert Book 1: Dune (Currently Reading)
    await db.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'book-dune',
        title: 'Dune',
        authors: jsonEncode(['Frank Herbert']),
        pageCount: const drift.Value(680),
        format: const drift.Value('hardcover'),
        status: 'reading',
        lastReadPage: const drift.Value(245),
        seriesName: const drift.Value('Dune Chronicles'),
        seriesIndex: const drift.Value(1.0),
        spineColorHex: 0xFF8A5D3B,
        spineTextHex: 0xFFFFFFFF,
        rating: const drift.Value(4.5),
        ratingPlot: const drift.Value(5.0),
        ratingCharacters: const drift.Value(4.5),
        ratingWriting: const drift.Value(4.5),
        ratingPacing: const drift.Value(4.0),
        description: const drift.Value(
            'Set on the desert planet Arrakis, Dune tells the story of Paul Atreides as his family accepts the stewardship of the dangerous planet.'),
        publisher: const drift.Value('Chilton Books'),
        publishYear: const drift.Value('1965'),
        createdAt: now - 86400000 * 5,
        updatedAt: now,
        lastReadAt: drift.Value(now - 3600000),
      ),
    );

    // Insert Book 2: Neuromancer (Finished)
    await db.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'book-neuro',
        title: 'Neuromancer',
        authors: jsonEncode(['William Gibson']),
        pageCount: const drift.Value(271),
        format: const drift.Value('paperback'),
        status: 'finished',
        lastReadPage: const drift.Value(271),
        spineColorHex: 0xFF0D2538,
        spineTextHex: 0xFF50E3C2,
        rating: const drift.Value(4.75),
        description: const drift.Value(
            'Case had been the sharpest data-thief in the business, until he crossed the wrong people.'),
        publisher: const drift.Value('Ace'),
        publishYear: const drift.Value('1984'),
        createdAt: now - 86400000 * 12,
        updatedAt: now,
        lastReadAt: drift.Value(now - 86400000),
      ),
    );

    // Insert Book 3: Project Hail Mary (TBR / Favorites)
    await db.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'book-phm',
        title: 'Project Hail Mary',
        authors: jsonEncode(['Andy Weir']),
        pageCount: const drift.Value(496),
        format: const drift.Value('hardcover'),
        status: 'tbr',
        lastReadPage: const drift.Value(1),
        spineColorHex: 0xFFD4881A,
        spineTextHex: 0xFFFFFFFF,
        rating: const drift.Value(5.0),
        description: const drift.Value(
            'Ryland Grace is the sole survivor on a desperate, chance mission—and if he fails, humanity and the earth itself are doomed.'),
        publisher: const drift.Value('Ballantine Books'),
        publishYear: const drift.Value('2021'),
        createdAt: now - 86400000 * 2,
        updatedAt: now,
      ),
    );

    // Insert Book 4: The Hobbit (Lent & Overdue)
    await db.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'book-hobbit',
        title: 'The Hobbit',
        subtitle: const drift.Value('Samwise Gamgee'),
        authors: jsonEncode(['J.R.R. Tolkien']),
        pageCount: const drift.Value(310),
        format: const drift.Value('hardcover'),
        status: 'lent',
        lastReadPage: const drift.Value(310),
        finishedAt: drift.Value(now - 86400000 * 60),
        lentAt: drift.Value(now - 86400000 * 18),
        remindAfterDays: const drift.Value(14),
        spineColorHex: 0xFF2D6A4F,
        spineTextHex: 0xFFFFFFFF,
        rating: const drift.Value(4.8),
        description: const drift.Value(
            'Bilbo Baggins is swept into a quest to reclaim the lost Dwarf Kingdom of Erebor.'),
        publisher: const drift.Value('George Allen & Unwin'),
        publishYear: const drift.Value('1937'),
        createdAt: now - 86400000 * 90,
        updatedAt: now,
      ),
    );

    // Insert Book 5: Project Hail Mary (Audiobook Edition)
    await db.bookDao.insertBook(
      BooksCompanion.insert(
        id: 'book-phm-audio',
        title: 'Project Hail Mary (Audio)',
        authors: jsonEncode(['Andy Weir']),
        pageCount: const drift.Value(496),
        format: const drift.Value('audiobook'),
        status: 'reading',
        lastReadPage: const drift.Value(1),
        audioPath: const drift.Value('audiobooks/phm.mp3'),
        totalDurationMinutes: const drift.Value(970),
        listenedDurationMinutes: const drift.Value(185),
        spineColorHex: 0xFF1F4E5F,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now - 86400000 * 4,
        updatedAt: now,
      ),
    );

    // Add shelf items to "default-shelf-reading"
    await db.shelfDao.insertShelfItems([
      ShelfItemsCompanion.insert(
        id: 'si-1',
        shelfId: 'default-shelf-reading',
        itemType: 'book',
        bookId: const drift.Value('book-dune'),
        displayMode: const drift.Value('spine'),
        positionIndex: 0,
      ),
      ShelfItemsCompanion.insert(
        id: 'si-2',
        shelfId: 'default-shelf-reading',
        itemType: 'prop',
        propAssetId: const drift.Value('plant_monstera'),
        positionIndex: 1,
      ),
      ShelfItemsCompanion.insert(
        id: 'si-3',
        shelfId: 'default-shelf-reading',
        itemType: 'book',
        bookId: const drift.Value('book-neuro'),
        displayMode: const drift.Value('spine'),
        positionIndex: 2,
      ),
      ShelfItemsCompanion.insert(
        id: 'si-4',
        shelfId: 'default-shelf-reading',
        itemType: 'prop',
        propAssetId: const drift.Value('candle_amber'),
        positionIndex: 3,
      ),
    ]);

    // Add shelf items to "default-shelf-favorites"
    await db.shelfDao.insertShelfItems([
      ShelfItemsCompanion.insert(
        id: 'si-5',
        shelfId: 'default-shelf-favorites',
        itemType: 'book',
        bookId: const drift.Value('book-phm'),
        displayMode: const drift.Value('spine'),
        positionIndex: 0,
      ),
      ShelfItemsCompanion.insert(
        id: 'si-6',
        shelfId: 'default-shelf-favorites',
        itemType: 'book',
        bookId: const drift.Value('book-hobbit'),
        displayMode: const drift.Value('spine'),
        positionIndex: 1,
      ),
    ]);

    // Add Reading Sessions (for Dune + recent completion stats)
    await db.sessionDao.insertSession(
      ReadingSessionsCompanion.insert(
        id: 'sess-1',
        bookId: 'book-dune',
        startTime: now - 3600000 * 2,
        durationSeconds: 1800,
        startPage: 200,
        endPage: 245,
      ),
    );
    await db.sessionDao.insertSession(
      ReadingSessionsCompanion.insert(
        id: 'sess-2',
        bookId: 'book-dune',
        startTime: now - 86400000,
        durationSeconds: 2400,
        startPage: 150,
        endPage: 200,
      ),
    );

    // Add Read Cycles on Dune (Cycle #1 completed + active reread Cycle #2)
    await db.sessionDao.insertReadCycle(
      ReadCyclesCompanion.insert(
        id: 'cycle-1',
        bookId: 'book-dune',
        cycleNumber: const drift.Value(1),
        startedAt: drift.Value(now - 86400000 * 120),
        finishedAt: drift.Value(now - 86400000 * 90),
        rating: const drift.Value(4.5),
        notes: const drift.Value('First unforgettable read on paper.'),
        createdAt: now - 86400000 * 90,
      ),
    );
    await db.sessionDao.insertReadCycle(
      ReadCyclesCompanion.insert(
        id: 'cycle-2',
        bookId: 'book-dune',
        cycleNumber: const drift.Value(2),
        startedAt: drift.Value(now - 86400000 * 5),
        rating: const drift.Value(5.0),
        notes: const drift.Value('Spotting new foreshadowing on reread.'),
        createdAt: now - 86400000 * 5,
      ),
    );

    // Add Active Custom Reading Challenge
    await db.sessionDao.upsertReadingChallenge(
      ReadingChallengesCompanion.insert(
        id: 'chal-1',
        title: '2026 Sci-Fi Sprint',
        description: const drift.Value('Finish 5 speculative classics'),
        metricType: const drift.Value('books'),
        targetValue: 5,
        startDateMs: DateTime(DateTime.now().year, 1, 1).millisecondsSinceEpoch,
        endDateMs: DateTime(DateTime.now().year, 12, 31).millisecondsSinceEpoch,
        createdAt: now - 86400000 * 10,
        updatedAt: now,
      ),
    );

    // Add Book Notes (Quotes, Thoughts, and Persistent EPUB Highlights)
    await db.sessionDao.insertNote(
      BookNotesCompanion.insert(
        id: 'note-1',
        bookId: 'book-dune',
        noteType: 'quote',
        content: 'delicate care that the balances are correct',
        pageNumber: const drift.Value(1),
        paragraphIndex: const drift.Value(0),
        highlightColor: const drift.Value('amber'),
        annotation: const drift.Value('Key opening maxim'),
        createdAt: now - 3600000 * 5,
      ),
    );
    await db.sessionDao.insertNote(
      BookNotesCompanion.insert(
        id: 'note-2',
        bookId: 'book-dune',
        noteType: 'quote',
        content: 'great dunes of the deep desert',
        pageNumber: const drift.Value(1),
        paragraphIndex: const drift.Value(1),
        highlightColor: const drift.Value('mint'),
        createdAt: now - 3600000 * 4,
      ),
    );
    await db.sessionDao.insertNote(
      BookNotesCompanion.insert(
        id: 'note-3',
        bookId: 'book-dune',
        noteType: 'thought',
        content:
            'The ecology of Arrakis and the cultural evolution of the Fremen is masterclass worldbuilding.',
        pageNumber: const drift.Value(142),
        createdAt: now - 3600000 * 3,
      ),
    );

    // Wait for DB reactive updates and precache prop PNGs so bitmaps render cleanly
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(ReadSanctuaryApp));
      for (final asset in const [
        'assets/images/props/plant_monstera.png',
        'assets/images/props/plant_succulent.png',
        'assets/images/props/candle_amber.png',
        'assets/images/props/cup_coffee.png',
        'assets/images/props/bookend_brass.png',
        'assets/images/props/cat_sleeping.png',
        'assets/images/props/clock_vintage.png',
      ]) {
        await precacheImage(AssetImage(asset), ctx);
      }
    });
    await tester.pumpAndSettle();
    await saveScreenshot(
        tester, appKey, '01_bookshelf_3d/02_populated_shelves.png');

    // ---------------------------------------------------------
    // 3. REORDER MODE ON BOOKSHELF
    // ---------------------------------------------------------
    final reorderBtn =
        find.byTooltip('Reorder Books & Props').evaluate().isNotEmpty
            ? find.byTooltip('Reorder Books & Props')
            : find.byTooltip('Reorder Books');
    expect(reorderBtn, findsOneWidget);
    await tester.tap(reorderBtn);
    await tester.pumpAndSettle();
    await saveScreenshot(tester, appKey, '01_bookshelf_3d/03_reorder_mode.png');

    // Exit reorder mode
    final doneReorderBtn = find.byTooltip('Done Reordering');
    await tester.tap(doneReorderBtn);
    await tester.pumpAndSettle();

    // ---------------------------------------------------------
    // 4. ADD BOOK DIALOG
    // ---------------------------------------------------------
    final addBookFab = find.widgetWithText(FloatingActionButton, 'Add Book');
    await tester.tap(addBookFab);
    await tester.pumpAndSettle();
    await saveScreenshot(
        tester, appKey, '01_bookshelf_3d/05_add_book_dialog.png');

    // Dismiss dialog
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Shelf Customization & Props (Wood theme, Wall theme, Props)
    final shelfMoreBtn = find.byIcon(Icons.more_horiz);
    if (shelfMoreBtn.evaluate().isNotEmpty) {
      // Wood Theme Dialog
      await tester.tap(shelfMoreBtn.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change Wood Style'));
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '01_bookshelf_3d/06_wood_theme_dialog.png');
      Navigator.of(tester.element(find.byType(SimpleDialog))).pop();
      await tester.pumpAndSettle();

      // Wall Theme Dialog
      await tester.tap(shelfMoreBtn.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change Background Theme'));
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '01_bookshelf_3d/07_wall_theme_dialog.png');
      Navigator.of(tester.element(find.byType(SimpleDialog))).pop();
      await tester.pumpAndSettle();

      // Prop Selection Sheet
      await tester.tap(shelfMoreBtn.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Prop / Spacer'));
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '01_bookshelf_3d/08_prop_selection_sheet.png');
      Navigator.of(tester.element(find.byType(PropSelectionSheet))).pop();
      await tester.pumpAndSettle();

      // Shelf Lighting Overlay Dialog
      await tester.tap(shelfMoreBtn.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shelf Lighting'));
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '01_bookshelf_3d/09_shelf_lighting_dialog.png');
      Navigator.of(tester.element(find.byType(SimpleDialog))).pop();
      await tester.pumpAndSettle();
    }

    // TBR Pick-Next Roulette Sheet & Spin Flow
    final rouletteMenuTrigger = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.more_vert),
    );
    await tester.tap(rouletteMenuTrigger);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pick Next Read (Roulette)'));
    await tester.pumpAndSettle();
    final pickBtn = find.text('Pick From My TBR');
    expect(pickBtn, findsOneWidget);
    await tester.tap(pickBtn);
    await tester.pumpAndSettle();
    expect(find.byType(TbrRouletteSheet), findsOneWidget);
    await saveScreenshot(
        tester, appKey, '01_bookshelf_3d/10_tbr_roulette_sheet.png');
    Navigator.of(tester.element(find.byType(TbrRouletteSheet))).pop();
    await tester.pumpAndSettle();

    // ---------------------------------------------------------
    // 5. ADD SHELF DIALOG
    // ---------------------------------------------------------
    final appBarMoreBtn = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.more_vert),
    );
    await tester.tap(appBarMoreBtn);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Shelf'));
    await tester.pumpAndSettle();
    await saveScreenshot(
        tester, appKey, '01_bookshelf_3d/04_add_shelf_dialog.png');

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // ---------------------------------------------------------
    // 6. TOGGLE TO 2D MIHON LIBRARY GRID (02_library_grid_and_filter)
    // ---------------------------------------------------------
    final viewToggleBtn = find.byTooltip('View Library Grid');
    expect(viewToggleBtn, findsOneWidget);
    await tester.tap(viewToggleBtn);
    await tester.pumpAndSettle();

    await saveScreenshot(
        tester, appKey, '02_library_grid_and_filter/01_library_grid_view.png');

    // Toggle to List View
    final listViewToggle = find.byTooltip('List View');
    expect(listViewToggle, findsOneWidget);
    await tester.tap(listViewToggle);
    await tester.pumpAndSettle();

    await saveScreenshot(
        tester, appKey, '02_library_grid_and_filter/02_library_list_view.png');

    // Toggle back to Grid View
    final gridViewToggle = find.byTooltip('Grid View');
    await tester.tap(gridViewToggle);
    await tester.pumpAndSettle();

    // Series Tracker View
    final seriesToggle = find.byTooltip('Series Tracker');
    if (seriesToggle.evaluate().isNotEmpty) {
      await tester.tap(seriesToggle);
      await tester.pumpAndSettle();
      await saveScreenshot(tester, appKey,
          '02_library_grid_and_filter/06_series_tracker_view.png');
      await tester.tap(seriesToggle);
      await tester.pumpAndSettle();
    }

    // Filter Bottom Sheet (Filter Tab)
    final filterBtn = find.byTooltip('Filter & Sort');
    expect(filterBtn, findsOneWidget);
    await tester.tap(filterBtn);
    await tester.pumpAndSettle();

    await saveScreenshot(tester, appKey,
        '02_library_grid_and_filter/04_filter_bottom_sheet_filter_tab.png');

    // Switch to Sort Tab
    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();

    await saveScreenshot(tester, appKey,
        '02_library_grid_and_filter/05_filter_bottom_sheet_sort_tab.png');

    // Close bottom sheet
    Navigator.of(tester.element(find.byType(LibraryFilterBottomSheet))).pop();
    await tester.pumpAndSettle();

    // Live FTS Search
    final searchBtn = find.byTooltip('Search Library');
    expect(searchBtn, findsOneWidget);
    await tester.tap(searchBtn);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'desert Arrakis');
    await tester.pump();
    final container =
        ProviderScope.containerOf(tester.element(find.byType(TextField).first));
    await container.read(filteredBooksProvider.future);
    await tester.pump();

    await saveScreenshot(
        tester, appKey, '02_library_grid_and_filter/03_fts_live_search.png');

    // Clear search
    final clearSearch = find.byIcon(Icons.clear);
    if (clearSearch.evaluate().isNotEmpty) {
      await tester.tap(clearSearch);
      await tester.pumpAndSettle();
    }

    // ---------------------------------------------------------
    // 7. BOOK DETAIL SCREEN (03_book_detail)
    // ---------------------------------------------------------
    // Tap Dune card to open BookDetailScreen
    await tester.tap(find.text('Dune').first);
    await tester.pumpAndSettle();

    await saveScreenshot(
        tester, appKey, '03_book_detail/01_book_detail_overview.png');

    // Edit Details Dialog
    final editBtn = find.byTooltip('Edit Details');
    if (editBtn.evaluate().isNotEmpty) {
      await tester.tap(editBtn.first);
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '03_book_detail/04_edit_book_dialog.png');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }

    // Scroll moderately to display Action Buttons, Sub-Ratings & top of Quotes & Notes
    await tester.drag(find.byType(ListView).first, const Offset(0, -340));
    await tester.pumpAndSettle();
    await saveScreenshot(
        tester, appKey, '03_book_detail/02_book_detail_notes_tab.png');

    // Scroll further down to Read History & Rereads + Reading Sessions
    await tester.scrollUntilVisible(
      find.text('Reading Sessions'),
      260,
      scrollable: find
          .descendant(
            of: find.byType(ListView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Reading Sessions'));
    await tester.pumpAndSettle();
    await saveScreenshot(
        tester, appKey, '03_book_detail/03_book_detail_sessions_tab.png');

    // Scroll back to top before launching 3D viewer
    await tester.drag(find.byType(ListView).first, const Offset(0, 900));
    await tester.pumpAndSettle();

    // ---------------------------------------------------------
    // 8. INTERACTIVE 3D BOOK VIEWER (04_3d_book_viewer)
    // ---------------------------------------------------------
    final inspectBtn = find.byIcon(Icons.view_in_ar);
    if (inspectBtn.evaluate().isNotEmpty) {
      await tester.tap(inspectBtn.first);
      await tester.pumpAndSettle();

      await saveScreenshot(
          tester, appKey, '04_3d_book_viewer/01_3d_front_angle.png');

      // Drag to rotate to spine
      await tester.drag(
          find.byType(Interactive3dBookViewer), const Offset(150, 0));
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '04_3d_book_viewer/02_3d_spine_view.png');

      // Rotate cleanly to Back Cover preset
      final backChip = find.text('Back Cover');
      if (backChip.evaluate().isNotEmpty) {
        await tester.tap(backChip.first);
        await tester.pumpAndSettle();
      } else {
        await tester.drag(
            find.byType(Interactive3dBookViewer), const Offset(200, 0));
        await tester.pumpAndSettle();
      }
      await saveScreenshot(
          tester, appKey, '04_3d_book_viewer/03_3d_back_cover.png');

      // Close 3D viewer
      final close3d = find.byIcon(Icons.close);
      if (close3d.evaluate().isNotEmpty) {
        await tester.tap(close3d.first);
        await tester.pumpAndSettle();
      }
    }

    // Pop BookDetailScreen back to Bookshelf
    final backBtn = find.byType(BackButton);
    if (backBtn.evaluate().isNotEmpty) {
      await tester.tap(backBtn.first);
      await tester.pumpAndSettle();
    }

    // Open Lent Book Detail & Validate Due-Date Warning Banner
    final navForLent = tester.state<NavigatorState>(find.byType(Navigator));
    navForLent.push(
      MaterialPageRoute(
        builder: (_) => const BookDetailScreen(bookId: 'book-hobbit'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('The Hobbit'), findsWidgets);
    await saveScreenshot(
        tester, appKey, '03_book_detail/05_lent_book_detail.png');
    navForLent.pop();
    await tester.pumpAndSettle();

    // ---------------------------------------------------------
    // 9. MANAGE SHELVES SCREEN (07_manage_shelves)
    // ---------------------------------------------------------
    final appBarMoreForManage = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.more_vert),
    );
    await tester.tap(appBarMoreForManage);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manage Shelves'));
    await tester.pumpAndSettle();

    await saveScreenshot(
        tester, appKey, '07_manage_shelves/01_manage_shelves_list.png');

    // Tap edit to show rename dialog
    final editShelfBtn = find.byIcon(Icons.edit_outlined).first;
    await tester.tap(editShelfBtn);
    await tester.pumpAndSettle();

    await saveScreenshot(
        tester, appKey, '07_manage_shelves/02_rename_shelf_dialog.png');

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Pop ManageShelvesScreen
    final backFromManage = find.byType(BackButton);
    if (backFromManage.evaluate().isNotEmpty) {
      await tester.tap(backFromManage.first);
      await tester.pumpAndSettle();
    }

    // Open Lending Dashboard & Validate Overdue Banner
    final moreForLending = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.more_vert),
    );
    await tester.tap(moreForLending);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lending Dashboard'));
    await tester.pumpAndSettle();
    expect(find.byType(LendingDashboardScreen), findsOneWidget);
    expect(find.text('The Hobbit'), findsWidgets);
    await saveScreenshot(
        tester, appKey, '07_manage_shelves/03_lending_dashboard.png');
    final backFromLending = find.byType(BackButton);
    if (backFromLending.evaluate().isNotEmpty) {
      await tester.tap(backFromLending.first);
      await tester.pumpAndSettle();
    }

    // ---------------------------------------------------------
    // 10. BOOK SEARCH & FREE E-BOOKS SCREEN (05_search_and_free_books)
    // ---------------------------------------------------------
    final appBarMoreForSearch = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.more_vert),
    );
    await tester.tap(appBarMoreForSearch);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Find Free Books'));
    await tester.pumpAndSettle();

    await saveScreenshot(
        tester, appKey, '05_search_and_free_books/01_search_screen_empty.png');

    // Enter search query and perform search
    await tester.enterText(find.byType(TextField).first, 'Frankenstein');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Search'));
    await tester.pumpAndSettle();

    await saveScreenshot(
        tester, appKey, '05_search_and_free_books/02_search_results.png');

    // Open OPDS Catalog Browser with Pre-Loaded Catalog Feed
    final navForOpds = tester.state<NavigatorState>(find.byType(Navigator));
    navForOpds.push(
      MaterialPageRoute(
        builder: (_) => const OpdsBrowserScreen(
          initialFeed: OpdsFeed(
            title: 'Standard Ebooks OPDS Catalog',
            feedUrl: 'https://standardebooks.org/feeds/opds/all',
            entries: [
              OpdsEntry(
                id: 'opds-1',
                title: 'Meditationes',
                authors: ['Marcus Aurelius'],
                summary:
                    'Private philosophical reflections on Stoic discipline.',
                publishedYear: '180',
                acquisitions: [
                  OpdsLink(
                    href: 'https://standardebooks.org/meditations.epub',
                    rel: 'http://opds-spec.org/acquisition',
                    type: 'application/epub+zip',
                  ),
                ],
              ),
              OpdsEntry(
                id: 'opds-2',
                title: 'Science Fiction Subsection',
                subsectionUrl: 'https://standardebooks.org/subjects/sci-fi',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OpdsBrowserScreen), findsOneWidget);
    await saveScreenshot(
        tester, appKey, '05_search_and_free_books/03_opds_browser_screen.png');
    navForOpds.pop();
    await tester.pumpAndSettle();

    // Pop search screen
    final backFromSearch = find.byType(BackButton);
    if (backFromSearch.evaluate().isNotEmpty) {
      await tester.tap(backFromSearch.first);
      await tester.pumpAndSettle();
    }

    // ---------------------------------------------------------
    // 11. BARCODE SCANNER SCREEN (06_scanner)
    // ---------------------------------------------------------
    final barcodeIcon = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.qr_code_scanner),
    );
    await tester.tap(barcodeIcon);
    await tester.pumpAndSettle();

    await saveScreenshot(tester, appKey, '06_scanner/01_barcode_scanner.png');

    // Pop scanner screen
    final backFromScanner = find.byType(BackButton);
    if (backFromScanner.evaluate().isNotEmpty) {
      await tester.tap(backFromScanner);
      await tester.pumpAndSettle();
    }

    // OCR Quote Scanner Screen
    final navForOcr = tester.state<NavigatorState>(find.byType(Navigator));
    navForOcr.push(
      MaterialPageRoute(
        builder: (_) => const OcrQuoteScanner(
          bookId: 'book-dune',
          bookTitle: 'Dune',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OcrQuoteScanner), findsOneWidget);
    await saveScreenshot(tester, appKey, '06_scanner/02_ocr_quote_scanner.png');
    navForOcr.pop();
    await tester.pumpAndSettle();

    // ---------------------------------------------------------
    // 12. READING TIMER SCREEN (08_reading_timer)
    // ---------------------------------------------------------
    // Push timer directly for book-dune
    final duneBook = await db.bookDao.getBookById('book-dune');
    if (duneBook != null) {
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(
        MaterialPageRoute(
          builder: (_) => ReadingTimerScreen(
            book: duneBook,
            initialStartPage: 245,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await saveScreenshot(
          tester, appKey, '08_reading_timer/01_reading_timer_active.png');

      // Manual Session Log Dialog
      final timerContext = tester.element(find.byType(ReadingTimerScreen));
      LogManualSessionDialog.show(timerContext, book: duneBook);
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '08_reading_timer/02_log_manual_session_dialog.png');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Pop reading timer to cancel timer cleanly
      nav.pop();
      await tester.pumpAndSettle();
    }

    // Audiobook Player & Sleep Timer Countdown Controls
    final audioBook = await db.bookDao.getBookById('book-phm-audio');
    if (audioBook != null) {
      final navAudio = tester.state<NavigatorState>(find.byType(Navigator));
      await tester.runAsync(() async {
        navAudio.push(
          MaterialPageRoute(
            builder: (_) => ReadingTimerScreen(book: audioBook),
          ),
        );
        await tester.pump();
        await Future.delayed(const Duration(milliseconds: 120));
      });
      await tester.pump(const Duration(milliseconds: 400));
      await tester.scrollUntilVisible(
        find.text('Audiobook Player'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('15m'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Stops in 15:00'), findsOneWidget);
      await saveScreenshot(tester, appKey,
          '08_reading_timer/03_audiobook_player_and_sleep_timer.png');
      navAudio.pop();
      await tester.pumpAndSettle();
    }

    // ---------------------------------------------------------
    // 13. STATS & ANALYTICS SCREEN (09_stats_screen)
    // ---------------------------------------------------------
    // Switch bottom nav to Stats (index 1)
    await tester.tap(find.byIcon(Icons.bar_chart));
    await tester.pumpAndSettle();

    await saveScreenshot(
        tester, appKey, '09_stats_screen/01_stats_overview.png');

    // Scroll cleanly to Custom Challenges + Charts and Monthly Wrap-Up Card
    final statsList = find.byType(ListView);
    if (statsList.evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(
        find.text('Custom Reading Challenges'),
        260,
        scrollable: find
            .descendant(
              of: statsList.first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text('Custom Reading Challenges'));
      await tester.pumpAndSettle();
      await saveScreenshot(tester, appKey,
          '09_stats_screen/02_custom_challenges_and_charts.png');

      await tester.scrollUntilVisible(
        find.byType(MonthlyWrapUpCard),
        280,
        scrollable: find
            .descendant(
              of: statsList.first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.byType(MonthlyWrapUpCard));
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '09_stats_screen/03_monthly_wrap_up_card.png');
    }

    // ---------------------------------------------------------
    // 14. SETTINGS & DATA BACKUP SCREEN (10_settings_and_backup)
    // ---------------------------------------------------------
    // Switch bottom nav to Settings & Backup (index 2)
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    await saveScreenshot(tester, appKey,
        '10_settings_and_backup/01_settings_backup_overview.png');

    // Pro Paywall Sheet (tap ProStatusBanner at top)
    final proBanner = find.byType(ProStatusBanner);
    if (proBanner.evaluate().isNotEmpty) {
      await tester.tap(proBanner);
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '10_settings_and_backup/02_pro_paywall_sheet.png');
      Navigator.of(tester.element(find.byType(ProPaywallSheet))).pop();
      await tester.pumpAndSettle();
    }

    // Gift Redeem Dialog
    final giftTile = find.text('Redeem Gift Code / Voucher');
    if (giftTile.evaluate().isNotEmpty) {
      await tester.tap(giftTile);
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '10_settings_and_backup/03_gift_redeem_dialog.png');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }

    // RSBK Conflict Review Sheet (.rsbk Diff Preview)
    if (duneBook != null) {
      final settingsCtx = tester.element(find.byType(ProStatusBanner));
      RsbkConflictReviewSheet.show(
        settingsCtx,
        preview: BackupDiffPreview(
          schemaVersion: 4,
          appVersion: '1.3.0',
          deviceId: 'pixel-9-pro',
          exportedAt: now,
          unchangedBooksCount: 4,
          shelvesToAddOrUpdate: 1,
          sessionsToAdd: 2,
          notesToAdd: 3,
          readCyclesToAdd: 2,
          challengesToAddOrUpdate: 1,
          bookChanges: [
            const BookConflictItem(
              decisionKey: 'book-new',
              incomingId: 'book-new',
              title: 'Foundation',
              localBook: null,
              incomingRaw: {'id': 'book-new', 'title': 'Foundation'},
              localUpdatedAt: 0,
              incomingUpdatedAt: 1000,
              fieldDiffs: [
                BackupFieldDiff(
                  fieldLabel: 'Status',
                  localValue: 'Not in library',
                  incomingValue: 'tbr',
                ),
              ],
              defaultResolution: ConflictResolution.useBackup,
            ),
            BookConflictItem(
              decisionKey: 'book-dune',
              incomingId: 'book-dune',
              title: 'Dune',
              localBook: duneBook,
              incomingRaw: {
                'id': 'book-dune',
                'title': 'Dune',
                'status': 'finished',
              },
              localUpdatedAt: now,
              incomingUpdatedAt: now - 3600000,
              fieldDiffs: const [
                BackupFieldDiff(
                  fieldLabel: 'Last Page',
                  localValue: '245',
                  incomingValue: '680',
                ),
              ],
              defaultResolution: ConflictResolution.keepLocal,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RsbkConflictReviewSheet), findsOneWidget);
      await saveScreenshot(tester, appKey,
          '10_settings_and_backup/04_rsbk_conflict_review_sheet.png');
      Navigator.of(tester.element(find.byType(RsbkConflictReviewSheet))).pop();
      await tester.pumpAndSettle();
    }

    // Diagnostic Logs Viewer Screen (via Settings tile navigation)
    final diagTile = find.text('Diagnostic Error Logs');
    await tester.scrollUntilVisible(
      diagTile,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(diagTile);
    await tester.pumpAndSettle();
    expect(find.byType(DiagnosticLogsScreen), findsOneWidget);
    expect(find.text('AppBoot'), findsOneWidget);
    await saveScreenshot(
        tester, appKey, '10_settings_and_backup/05_diagnostic_logs_screen.png');
    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();

    // ---------------------------------------------------------
    // 15. SPINE CROPPER SCREEN (11_spine_cropper)
    // ---------------------------------------------------------
    final navRoot = tester.state<NavigatorState>(find.byType(Navigator));
    navRoot.push(
      MaterialPageRoute(
        builder: (_) => const SpineCropperScreen(bookId: 'book-dune'),
      ),
    );
    await tester.pumpAndSettle();
    await saveScreenshot(
        tester, appKey, '11_spine_cropper/01_spine_cropper_screen.png');
    navRoot.pop();
    await tester.pumpAndSettle();

    // ---------------------------------------------------------
    // 16. EPUB READER SCREEN (12_reader)
    // ---------------------------------------------------------
    if (duneBook != null) {
      await tester.runAsync(() async {
        navRoot.push(
          MaterialPageRoute(
            builder: (_) => EpubReaderScreen(
              book: duneBook.copyWith(
                format: 'ebook',
                lastReadPage: 1,
                pdfPath: const drift.Value('books/dune.epub'),
              ),
            ),
          ),
        );
        await tester.pump();
        await Future.delayed(const Duration(milliseconds: 250));
      });
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '12_reader/01_epub_reader_screen.png');

      // Tap highlighted phrase span to open Highlight & Note Editor Sheet
      final richFinder = find.byWidgetPredicate(
        (w) =>
            w is RichText &&
            w.text.toPlainText().contains('delicate care that the balances'),
      );
      if (richFinder.evaluate().isNotEmpty) {
        final rich = tester.widget<RichText>(richFinder.first);
        TapGestureRecognizer? highlightRecognizer;
        rich.text.visitChildren((span) {
          if (span is TextSpan && span.recognizer is TapGestureRecognizer) {
            highlightRecognizer = span.recognizer! as TapGestureRecognizer;
            return false;
          }
          return true;
        });
        expect(highlightRecognizer, isNotNull);
        highlightRecognizer!.onTap?.call();
        await tester.pumpAndSettle();
        await saveScreenshot(
            tester, appKey, '12_reader/02_epub_highlight_editor_sheet.png');
        final closeSheet = find.byIcon(Icons.close);
        if (closeSheet.evaluate().isNotEmpty) {
          await tester.tap(closeSheet.first);
          await tester.pumpAndSettle();
        }
      }

      // Open Typography & Theme Settings Sheet
      await tester.tap(find.byTooltip('Typography & Theme'));
      await tester.pumpAndSettle();
      await saveScreenshot(
          tester, appKey, '12_reader/03_epub_typography_sheet.png');
      Navigator.of(navRoot.context).pop();
      await tester.pumpAndSettle();

      navRoot.pop();
      await tester.pumpAndSettle();

      // PDF Reader Screen (no-file recovery view validation)
      navRoot.push(
        MaterialPageRoute(
          builder: (_) => PdfReaderScreen(
            book: duneBook.copyWith(
              format: 'paperback',
              pdfPath: const drift.Value(null),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PdfReaderScreen), findsOneWidget);
      await saveScreenshot(
          tester, appKey, '12_reader/04_pdf_reader_screen.png');
      navRoot.pop();
      await tester.pumpAndSettle();
    }

    // Unmount widget tree and close DB so all reactive stream timers are drained
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await db.close();
    await tester.pump(Duration.zero);
    await tester.binding.setSurfaceSize(null);
  });
}
