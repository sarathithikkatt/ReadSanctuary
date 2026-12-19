# ReadSanctuary — Engineering Plan History (`plan.md`)

> **Status:** All foundational MVP phases, Hardening Roadmap Phases 1–4 (+ Visual E2E Audit fixes), **Phase 5 (Store Launch Readiness, Live Billing & Diagnostics)**, **Phase 6 (Deeper EPUB Reader, Rereads & Audiobook Controls)**, and **Phase 7 (Discovery, Custom Challenges & Ecosystem Bridges)** code items are **completed and verified** (`v1.3.0+4`).  
> **For Forward Planning:** Use [**ROADMAP.md**](ROADMAP.md) together with [**requirement.md**](requirement.md) and [**README_DEV.md**](README_DEV.md) to supply live store secrets, run physical-device `--profile` QA, and prioritize post-launch enhancements.

---

## Operating Invariants (Carry Forward Into All Future Work)
- **Clean Architecture & Pure Domain:** Keep `lib/domain/` 100% pure Dart (`test/domain/domain_purity_test.dart` enforces zero `flutter`, `drift`, or `flutter_riverpod` imports).
- **Relative Media Paths Only:** Store all images/eBooks/custom props relative to `<AppDocs>/media/` via `ImageStorageHelper` so `.rsbk` and `.zip` backups remain portable across OSes.
- **Permissive Dependencies Only:** Only MIT, BSD-2/3-Clause, or Apache-2.0 licensed packages.
- **Zero-Regression Gates:** Before closing any task, `flutter analyze --fatal-infos --fatal-warnings lib/`, `dart run tool/check_markdown_links.dart`, and `flutter test` must pass with 0 errors.

---

## Completed Foundation MVP (v1.0 – v1.1)

- [x] **MVP Phase 1 — Scaffolding & Drift Database (`AppDatabase` v1–v6)**: Drift tables (`books`, `shelves`, `shelf_items`, `book_shelves`, `reading_sessions`, `book_notes`, `books_fts`), DAOs, `ImageStorageHelper`, and pure-Dart domain layer.
- [x] **MVP Phase 2 — Dual-API Lookup, Palette & CSV Engine**: `OpenLibraryApi`, `GoogleBooksApi`, `BookLookupService`, `ColorExtractor`, `CsvImportService` (Goodreads/StoryGraph/Openreads), and `FreeBookService` (Standard Ebooks, Gutenberg, OpenLibrary/IA).
- [x] **MVP Phase 3 — 2.5D Bookshelf, Custom Props, 3D Viewer & Readers**: `WoodenShelfRow`, `BookSpine25DWidget`, `BookCoverTiltWidget`, `Interactive3dBookViewer` (6-face 3D model + back cover), `SpineCropperScreen`, `CustomPropsService`, `EpubReaderScreen` (`EpubService`), and `PdfReaderScreen`.
- [x] **MVP Phase 4 — Scanner, Focus Timer, OCR Quotes & Analytics**: `BarcodeScannerScreen` (Single & Batch modes), `ReadingTimerScreen` (`SharedPreferences` kill-resilience), `OcrQuoteScanner`, `StatsScreen` (`fl_chart` charts + streaks + manual backfill), and Android Home Widget (`ShelfWidgetService` / `ShelfHomeWidgetView`).
- [x] **MVP Phase 5 — Backups & Non-Hostile Pro Tiers**: `BackupArchiveService` (`.zip`), `GoogleDriveBackupService` (`appDataFolder` sync), `BackupSerializer` (`.rsbk`), and `ProUserNotifier` / `ProFeatureGate`.

---

## Completed Hardening & Scale Roadmap (v1.2.0+3)

- [x] **Hardening Phase 1 — Schema v7, Core Tracking & Data Resilience**:
  - Additive Drift Schema `v7` migration (`lastReadParagraphIndex`, `totalDurationMinutes`, `listenedDurationMinutes`, `lentAt`, `remindAfterDays`) verified via `SchemaVerifier`.
  - EPUB top-visible-paragraph resume (`EpubProgressHelper`) + `SelectionArea` **Save Quote** integration.
  - First-class Audiobook `hh:mm` progress (`AudiobookProgress`, `EditBookDialog`, `AddBookDialog`, `ReadingTimerScreen`).
  - Dedicated Series Tracker View (`seriesListProvider`, `LibraryGridView` fractional sorting + `nextUnread`).
  - Local Lending Reminders (`LendingReminderService` + `flutter_local_notifications`).
  - One-Tap FTS5 Index Rebuild (`BookDao.rebuildFtsIndex()` in `SettingsBackupScreen`).
  - `.rsbk` v2 backup format (v1 backward-compatible) & incremental SHA-256 `media_manifest.json` sync planning (`computeMediaSyncPlan`).
- [x] **Hardening Phase 2 — Security & Monetization Hardening**:
  - Ed25519 offline voucher verification (`OfflineVoucherVerifier` + `tool/voucher_cli.dart`), removing hardcoded promo codes.
  - 7-tap version footer debug menu restricted strictly to `kDebugMode`.
  - Non-hostile Pro perks: ambient soundscape mixer (`AmbientSoundscapeService` + `assets/audio/*.wav`), optional `ShelfLightingStyle` overlays (`WoodenShelfRow`), and Pro themes in `MonthlyWrapUpCard`.
- [x] **Hardening Phase 3 — Growth, UX Polish & Docs**:
  - Shareable `4:5` / `9:16` `MonthlyWrapUpCard` + `3.0x` `WrapUpExporter` (`StatsScreen`) with golden snapshot tests.
  - Cross-surface duplicate detection (`BookDuplicateDetector`) across scanner, search, manual entry, and CSV import (`skip`/`flag`/`allow`).
  - First-run 3-CTA onboarding card (`OnboardingCtaCard`) on `BookshelfScreen` (with `ShelfSection` keyed by `shelf.id`).
  - Documentation split (`README.md` vs. `README_DEV.md`) + `tool/check_markdown_links.dart`.
- [x] **Hardening Phase 4 — Scale, Accessibility & Release Automation**:
  - Deterministic large-library seeder (`LargeLibrarySeeder`: 2,000 books / 50 shelves / 5,000 notes) + `integration_test/large_library_perf_test.dart` (`windows-x64` verified: `12.35 ms` FTS5 avg, `14.07 ms` / `13.85 ms` frame averages) + `test_driver/perf_driver.dart`.
  - Accessibility & Dynamic Type audit (`Semantics` on spines, props, 3D viewer; `textContrastGuideline`, `labeledTapTargetGuideline`, and `TextScaler.linear(2.0)` zero-overflow suite).
  - CI/CD workflow (`.github/workflows/ci.yml`) automating lint, test coverage, and tagged `v*` AAB + unsigned iOS archive builds.
- [x] **Visual E2E Audit & Fixes (35 captures across 12 screen groups)**:
  - Fixed `BarcodeScannerScreen` `Batch` segment contrast, `ProPaywallSheet` & `GiftRedeemDialog` primary CTA contrast, Series Tracker badge overlap, `MonthlyWrapUpCard` `finishedAt ?? updatedAt` fallback, `EditBookDialog` label clipping, `Interactive3dBookViewer` embossing brand & silk ribbon clearance, prop `frameBuilder` fallbacks, `BookSearchScreen` button alignment, and `EpubReaderScreen` cross-platform `fontFamilyFallback`.

---

## Completed Phase 5 — Store Launch Readiness, Live Billing & Diagnostics (v1.3.0+4)

- [x] **RevenueCat `--dart-define` Platform Config & Live Paywall Flow**:
  - Added `RevenueCatConfig` (`REVENUECAT_ANDROID_KEY`, `REVENUECAT_IOS_KEY`, `REVENUECAT_MACOS_KEY`, `REVENUECAT_API_KEY`) and testable `RevenueCatGateway` inside `lib/data/services/revenuecat_service.dart`, initialized safely on launch via `ReadSanctuaryApp`.
  - Upgraded `ProPaywallSheet` to load store offerings (`fetchAvailablePackages`), select packages (`purchasePackageDetailed`), and expose `Restore Store Purchases` in both the paywall and `SettingsBackupScreen`.
- [x] **Privacy-Preserving Local Diagnostic Logs & Export**:
  - Built `DiagnosticLogService` (`<AppDocs>/logs/diagnostics.jsonl`, bounded ring buffer, zero tracking SDKs, automatic redaction of vouchers/bearer tokens/API keys) wired to `FlutterError.onError` and `PlatformDispatcher.instance.onError` in `lib/main.dart`.
  - Built `DiagnosticLogsScreen` accessible from `SettingsBackupScreen` with severity filter chips, clipboard copy, `.log` export/share, and log clearing.
- [x] **CI/CD, Android Keystore Readiness & Spine UX Polish**:
  - Updated `.github/workflows/ci.yml` triggers to `[main, master]` and added conditional Android keystore decoding + RevenueCat `--dart-define` secret flags; wired `android/app/build.gradle` for `key.properties` / CI env signing with debug fallback.
  - Added `TextScaler`-aware 2-line author wrap on wide spines (`>= 44dp`) in `BookSpine25DWidget`.

## Completed Phase 6 — Deeper EPUB Reader, Rereads & Audiobook Controls (`v1.3.0+4`)
- **Bundled Permissive Typography (`assets/fonts/`)**:
  - Bundled static SIL OFL 1.1 `Literata` (Serif) and `AtkinsonHyperlegible` (Accessible) `.ttf` families with `OFL-Literata.txt` and `OFL-AtkinsonHyperlegible.txt` in `assets/fonts/` and declared them in `pubspec.yaml` and `EpubReaderScreen`.
- **Persistent Visual Text Highlights in EPUB (Drift Schema v8)**:
  - Extended `book_notes` with `paragraph_index`, `highlight_color`, and `annotation`; added pure-Dart `EpubHighlightHelper` inline span splitting (`HighlightSegment`); wired `SelectionArea` (`Save Quote` and `Highlight Mint`) and tap-to-edit highlight annotation/color/delete sheet in `EpubReaderScreen`.
- **Reread Cycles (`read_cycles` / Drift Schema v8 / `.rsbk` v3)**:
  - Added `read_cycles` table, `ReadCycleEntity`, pure-Dart `ReadCycleStatsHelper` (`BookCompletionRecord`, `PeriodCompletionSummary`), `SessionDao` reread queries, `ReadCyclesSection` in `BookDetailScreen`, and reread-aware totals without double-counting in `StatsScreen` / `YearlyGoalCard`.
  - Updated `EpubReaderScreen._recordReadingSession()` to preserve original `books.finishedAt` on rereads and log reread completions; updated `.rsbk` to `schema_version: 3` (backward-compatible with v1 & v2) and added `SchemaVerifier` `v7 -> v8` migration test.
- **Audiobook Playback & Sleep Timer**:
  - Added `books.audio_path`, `ImageStorageHelper.pickAndSaveAudiobook` / `getAudiobooksDirectory` / `saveAudiobookBytes`, `AudiobookPlayerService` (`audioplayers`), `AmbientSoundscapeService.fadeOutAndPause`, sleep timer presets (`Off`, `15m`, `30m`, `45m`, `60m`, `End of Track`) + fade-out pause in `ReadingTimerScreen`, and attach/play controls in `BookActionButtons`.

## Completed Phase 7 — Discovery, Custom Challenges & Ecosystem Bridges (`v1.3.0+4`)
- **TBR Pick-Next Roulette & Custom Reading Challenges (Drift Schema v9 / `.rsbk` v4)**:
  - Added pure-Dart `TbrRouletteHelper` (`TbrLengthBucket`, mood presets, keyword, format, shelf filtering, and repeat avoidance) and `TbrRouletteSheet` wired from `BookshelfScreen` and `StatsScreen`.
  - Added `reading_challenges` Drift Schema v9 table, `ReadingChallengeEntity`, pure-Dart `ReadingChallengeProgressHelper`, `SessionDao` challenge streams/CRUD, `SchemaVerifier` `v8 -> v9` migration test, and `CustomChallengesSection` on `StatsScreen`.
- **Lending Dashboard & Overdue Filter**:
  - Added pure-Dart `LendingStatusHelper` (`daysOut`, `isOverdue`, urgency sorting), `overdueLentOnly` and `Lent` filters in `LibraryFilterState` / `filteredBooksProvider` / `LibraryFilterBottomSheet`, `LendingDashboardScreen`, `BookDao.markBookReturned`, and inline due/overdue badges + **Mark Returned** actions on `BookDetailHeader`.
- **OPDS & Calibre Library Sync**:
  - Added clean-room OPDS 1.2 Atom/XML catalog client (`OpdsCatalogService` supporting relative URLs, navigation subsections, search URI templates, pagination, optional HTTP Basic Auth, and `<AppDocs>/media/` downloads via `ImageStorageHelper`) and `OpdsBrowserScreen` reachable from `BookshelfScreen` and `BookSearchScreen`.
- **Interactive `.rsbk` Conflict Review Sheet**:
  - Added `BackupDiffPreview` / `RestoreBackupService.computeDiffPreview` + per-book `ConflictResolution` overrides, `GoogleDriveBackupService.downloadLatestRsbkSnapshot`, and `RsbkConflictReviewSheet` wired into both local `.rsbk` v4 imports and Google Drive cloud restores in `SettingsBackupScreen`.

---

## Next Steps
Proceed to [**ROADMAP.md**](ROADMAP.md) for remaining external release configuration (live RevenueCat SDK keys, signing keystores, physical Android/iOS `--profile` QA) and post-launch feature ideas.
