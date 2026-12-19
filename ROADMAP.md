# ReadSanctuary — Product & Engineering Roadmap (`ROADMAP.md`)

> **Purpose:** Single source of truth for **what is shipped today (`v1.3.0+4`)**, **verified test/performance baselines**, **known production release blockers**, and **post-release extension ideas** so another engineering or planning agent can break work down immediately without rediscovering the repository.

---

## Table of Contents
1. [Shipped Capabilities Baseline (v1.3.0+4)](#1-shipped-capabilities-baseline-v1304)
2. [Verified Test & Performance Baseline](#2-verified-test--performance-baseline)
3. [Known Release Blockers & Technical Gaps](#3-known-release-blockers--technical-gaps)
4. [Post-Release Extension Ideas](#4-post-release-extension-ideas)
5. [Planning Handoff Invariants](#5-planning-handoff-invariants)

---

## 1. Shipped Capabilities Baseline (`v1.3.0+4`)

### Core Library, Shelf UI & 3D Inspection
- **2.5D Virtual Bookshelf (`BookshelfScreen`, `WoodenShelfRow`, `ShelfSection`)**: Proportional page-count/format spines (`BookSpine25DWidget` with `TextScaler`-aware 2-line author wrapping on wide `>= 44dp` spines), cover-derived high-contrast lettering (`ColorExtractor`), custom cropped spines/back covers (`SpineCropperScreen`), face-out covers (`BookCoverTiltWidget`), wood & wall themes, optional Pro shelf lighting (`ShelfLightingStyle`), built-in + user-uploaded props (`CustomPropsService`), horizontal drag-reorder, and `3.0×` shelf PNG sharing.
- **First-Run Onboarding (`OnboardingCtaCard`)**: 3-action empty-state card (**Import Goodreads/StoryGraph**, **Scan Your First Shelf**, **Browse Free Classics**) displayed only when `books.isEmpty`.
- **Interactive 6-Face 3D Book Viewer (`Interactive3dBookViewer`)**: Pan/pinch/inertia/auto-orbit 3D inspection with camera presets, page-edge striations, silk bookmark ribbon, sub-ratings, and ISBN barcode.
- **Library Grid, List & Series Tracker (`LibraryGridView`, `seriesListProvider`)**: Toggleable shelf, grid, list, and series views; fractional `seriesIndex` (`#0.5`, `#1.5`) canonical sorting; completion %; `nextUnread` highlighting (skipping `finished` and `dnf`).
- **Live FTS5 Search & Filters (`BookDao`, `filteredBooksProvider`)**: SQLite FTS5 across titles, authors, descriptions, and notes + one-tap `rebuildFtsIndex()` in Settings.

### Intake, Multi-Format Reading & Habits
- **Intake, OPDS Sync & Duplicate Protection**: Single & Batch ISBN scanning (`BarcodeScannerScreen`), dual-API search (`BookLookupService`: OpenLibrary + Google Books), public-domain catalog search (`FreeBookService`: Standard Ebooks, Gutenberg, Internet Archive), clean-room OPDS 1.2 / Calibre Wi-Fi server browser (`OpdsCatalogService`, `OpdsBrowserScreen`) with optional HTTP Basic Auth, CSV import (`CsvImportService`: Goodreads/StoryGraph/Openreads), and cross-surface `BookDuplicateDetector` (ISBN-10 → ISBN-13 + normalized `(title, author)`).
- **Audiobook First-Class Tracking & Playback**: `hh:mm` duration fields, clamping & ratio calculations (`AudiobookProgress`), duration-aware `ReadingTimerScreen` / `EditBookDialog` / `AddBookDialog`, attached audiobook file storage (`books.audio_path`, `ImageStorageHelper.pickAndSaveAudiobook`), and in-app playback controls (`AudiobookPlayerService` via `audioplayers` + `BookActionButtons`).
- **In-App Readers**: Pure-Dart EPUB reader (`EpubReaderScreen`, `EpubService`) with Light/Sepia/Night themes, bundled SIL OFL 1.1 `Literata` (Serif) and `AtkinsonHyperlegible` (Accessible) typography, paragraph-level resume (`EpubProgressHelper`), persistent inline amber/mint text highlights & annotations (`book_notes` Schema v8, `EpubHighlightHelper`, **Save Quote** / **Highlight Mint**), and PDF viewer (`PdfReaderScreen`).
- **Discovery, Focus Timer, Soundscapes, Sleep Timer, Lending, Rereads, OCR & Reminders**: Interactive **TBR Pick-Next Roulette** (`TbrRouletteHelper`, `TbrRouletteSheet`) on `BookshelfScreen` / `StatsScreen`, **Lending Dashboard & Overdue Filter** (`LendingStatusHelper`, `LendingDashboardScreen`, `LibraryFilterBottomSheet`, `BookDetailHeader` **Mark Returned**), OS-kill-resilient stopwatch + looping ambient WAV mixer (`AmbientSoundscapeService`, `assets/audio/`), configurable sleep timer (`Off`, `15m`, `30m`, `45m`, `60m`, `End of Track`) with fade-out pause (`AmbientSoundscapeService.fadeOutAndPause`), multi-completion reread cycle tracking (`read_cycles` Schema v8, `ReadCyclesSection`) preserving original `finishedAt`, ML Kit OCR quote scanner (`OcrQuoteScanner`), streak calculation + manual backfill (`StreakCalculator`), and local return notifications (`LendingReminderService`).
- **Analytics, Custom Challenges & Shareable Wrap-Ups**: `StatsScreen` with user-defined **Custom Reading Challenges** (`reading_challenges` Schema v9, `ReadingChallengeProgressHelper`, `CustomChallengesSection`), reread-aware monthly/annual completions (`ReadCycleStatsHelper` without double-counting), 6-month pages bar chart, format donut chart, annual reading goal (`YearlyGoalCard`), and `4:5` / `9:16` `3.0×` `MonthlyWrapUpCard` + `WrapUpExporter`.

### Backups, Security, Accessibility & Automation
- **Local & Cloud Backups**: Free `.rsbk` v4 Gzipped JSON snapshots (v1/v2/v3 backward-compatible, preserving Schema v9 reread cycles, custom challenges, highlights, and audiobook paths) with an optional interactive **`.rsbk` Conflict Review & Diff Preview Sheet** (`BackupDiffPreview`, `RsbkConflictReviewSheet`) on both local and Google Drive restores, free `.zip` full DB + media archives (`BackupArchiveService`), RFC-4180 CSV export, and Pro Google Drive `appDataFolder` sync with SHA-256 `media_manifest.json` incremental diffing (`GoogleDriveBackupService.computeMediaSyncPlan`).
- **Monetization Security & Diagnostics**: Ed25519 offline voucher verification (`OfflineVoucherVerifier` + `tool/voucher_cli.dart`), RevenueCat `--dart-define` platform key resolution + live offerings/purchase/restore flow (`RevenueCatConfig`, `RevenueCatGateway`, `ProUserNotifier`, `ProPaywallSheet`), `ProFeatureGate`, `kDebugMode`-guarded 7-tap debug menu, and privacy-safe local crash/error logger & exporter (`DiagnosticLogService`, `DiagnosticLogsScreen`).
- **Accessibility & CI**: Semantic labels/hints/roles across 2.5D spines, props, and 3D viewer; `TextScaler.linear(2.0)` zero-overflow fixes; `.github/workflows/ci.yml` (`main`/`master`) automating lint, tests, conditional signed AAB, and unsigned iOS archive builds.

---

## 2. Verified Test & Performance Baseline

All checks below passed against the current codebase:
- **Static Analysis (`lib/`, `tool/`, `integration_test/`, `test_driver/`)**: `flutter analyze --no-pub --fatal-infos --fatal-warnings lib/ tool/ integration_test/ test_driver/` (plus Phases 6 & 7 test suites) reports **0 issues**.
- **Automated Test Suite (`test/`)**: `60` test files (`59` offline suites passing **229 test cases** with `flutter test --no-pub --exclude-tags integration`, plus `1` tagged live API test `test/data/live_integrations_test.dart`).
- **Windows Desktop Scale Benchmark (`integration_test/large_library_perf_test.dart`)**: Seeded `2,000` books, `50` shelves, and `5,000` notes on `windows-x64` — measured **12.35 ms** average FTS5 query latency and **14.07 ms** build / **13.85 ms** raster average across 225 scroll frames.
- **Visual E2E & Accessibility**: **35 screenshots** verified across 12 per-screen folders via `test/presentation/full_e2e_screenshots_test.dart` (`430×932` @ `2.0x`), plus WCAG contrast, labeled tap-target, golden wrap-up, and `2.0x` Dynamic Type coverage in `test/presentation/accessibility_test.dart` and `test/presentation/wrap_up_card_test.dart`.
- **Markdown Link Integrity**: `dart run tool/check_markdown_links.dart` validates all relative asset paths and `#anchor` links cleanly.

---

## 3. Known Release Blockers & Technical Gaps

Plan these before shipping to production stores or activating GitHub Actions:

1. **Production Secrets & Store Signing Configuration**:
   - Supply live Play Store / App Store RevenueCat SDK keys via `--dart-define=REVENUECAT_ANDROID_KEY=...` / `REVENUECAT_IOS_KEY=...` (or GitHub Actions secrets) and run sandbox purchase/restore QA on real devices (`RevenueCatConfig` and `ProPaywallSheet` in [`revenuecat_service.dart`](lib/data/services/revenuecat_service.dart) are ready).
   - Generate a dedicated production Ed25519 keypair via `dart run tool/voucher_cli.dart keygen`, store the private seed securely offline, and confirm [`OfflineVoucherVerifier.defaultPublicKeyBase64`](lib/data/services/offline_voucher_verifier.dart) matches before shipping signed vouchers.
   - Configure GitHub Actions signing secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) and iOS provisioning profiles/certificates for [`.github/workflows/ci.yml`](.github/workflows/ci.yml) / [`android/app/build.gradle`](android/app/build.gradle).
2. **Physical Mobile Device Profiling (`--profile`) & Widget QA**:
   - `integration_test/large_library_perf_test.dart` has been verified on `windows-x64`, not yet via `flutter drive --driver=test_driver/perf_driver.dart --target=integration_test/large_library_perf_test.dart --profile` on physical mid-range Android / iOS hardware.
   - Android/iOS Home Screen Widget (`ShelfWidgetService` / `ReadSanctuaryWidgetProvider.kt`) updates shelf summaries; deep-link taps and multi-widget pin telemetry still need physical Android/iOS QA.

---

## 4. Post-Release Extension Ideas

*(Phases 1–7 engineering work — including Store Billing & Diagnostics, Bundled OFL Typography & EPUB Highlights, Drift Schema v8/v9 `read_cycles` & `reading_challenges`, Audiobook Playback & Sleep Timer, TBR Roulette, Lending Dashboard, OPDS/Calibre Sync, and `.rsbk` v4 Interactive Conflict Review — is implemented in `v1.3.0+4`; only external live store keys/signing secrets and physical device `--profile` verification remain before store submission.)*

- **Reading Clubs & Privacy-First Local Export Cards**: Export single-book mini-zines or spoiler-tagged discussion prompts without requiring server accounts.
- **Kobo / PocketBook USB Annotations Import**: Parse user-selected `.annot` / SQLite highlights into `BookNotes` without proprietary SDK dependencies.
- **Desktop System Media Keys (`audio_service`)**: Bind OS lockscreen / notification media controls to `AudiobookPlayerService`.

---

## 5. Planning Handoff Invariants

When designing implementation plans from this roadmap, enforce these constraints:
1. Keep [`lib/domain/`](lib/domain/) free of Flutter, Drift, and Riverpod imports (`test/domain/domain_purity_test.dart`).
2. Keep `.rsbk` schema upgrades additive and backward-compatible (`BackupSerializer.currentSchemaVersion`).
3. Never commit Ed25519 private keys or store-signing secrets to source control (`OfflineVoucherVerifier`, `tool/voucher_cli.dart`).
4. Gate only non-essential cosmetics and Google Drive sync via `ProFeatureGate`; local backups, search, readers, timer, and accessibility remain **100% Free**.
5. Re-run `dart run tool/check_markdown_links.dart`, `flutter analyze --fatal-infos --fatal-warnings lib/`, and `flutter test --exclude-tags integration` at every milestone gate.
