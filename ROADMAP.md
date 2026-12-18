# ReadSanctuary — Product & Engineering Roadmap (`ROADMAP.md`)

> **Purpose:** Single source of truth for **what is shipped today (`v1.2.0+3`)**, **verified test/performance baselines**, **known production release blockers**, and **scoped next-phase epics (Phases 5–7)** so another engineering or planning agent can break work down immediately without rediscovering the repository.

---

## Table of Contents
1. [Shipped Capabilities Baseline (v1.2.0+3)](#1-shipped-capabilities-baseline-v1203)
2. [Verified Test & Performance Baseline](#2-verified-test--performance-baseline)
3. [Known Release Blockers & Technical Gaps](#3-known-release-blockers--technical-gaps)
4. [Next Planning Horizon (Candidate Phases 5–7)](#4-next-planning-horizon-candidate-phases-57)
5. [Planning Handoff Invariants](#5-planning-handoff-invariants)

---

## 1. Shipped Capabilities Baseline (`v1.2.0+3`)

### Core Library, Shelf UI & 3D Inspection
- **2.5D Virtual Bookshelf (`BookshelfScreen`, `WoodenShelfRow`, `ShelfSection`)**: Proportional page-count/format spines (`BookSpine25DWidget`), cover-derived high-contrast lettering (`ColorExtractor`), custom cropped spines/back covers (`SpineCropperScreen`), face-out covers (`BookCoverTiltWidget`), wood & wall themes, optional Pro shelf lighting (`ShelfLightingStyle`), built-in + user-uploaded props (`CustomPropsService`), horizontal drag-reorder, and `3.0×` shelf PNG sharing.
- **First-Run Onboarding (`OnboardingCtaCard`)**: 3-action empty-state card (**Import Goodreads/StoryGraph**, **Scan Your First Shelf**, **Browse Free Classics**) displayed only when `books.isEmpty`.
- **Interactive 6-Face 3D Book Viewer (`Interactive3dBookViewer`)**: Pan/pinch/inertia/auto-orbit 3D inspection with camera presets, page-edge striations, silk bookmark ribbon, sub-ratings, and ISBN barcode.
- **Library Grid, List & Series Tracker (`LibraryGridView`, `seriesListProvider`)**: Toggleable shelf, grid, list, and series views; fractional `seriesIndex` (`#0.5`, `#1.5`) canonical sorting; completion %; `nextUnread` highlighting (skipping `finished` and `dnf`).
- **Live FTS5 Search & Filters (`BookDao`, `filteredBooksProvider`)**: SQLite FTS5 across titles, authors, descriptions, and notes + one-tap `rebuildFtsIndex()` in Settings.

### Intake, Multi-Format Reading & Habits
- **Intake & Duplicate Protection**: Single & Batch ISBN scanning (`BarcodeScannerScreen`), dual-API search (`BookLookupService`: OpenLibrary + Google Books), public-domain catalog search (`FreeBookService`: Standard Ebooks, Gutenberg, Internet Archive), CSV import (`CsvImportService`: Goodreads/StoryGraph/Openreads), and cross-surface `BookDuplicateDetector` (ISBN-10 → ISBN-13 + normalized `(title, author)`).
- **Audiobook First-Class Tracking**: `hh:mm` duration fields, clamping & ratio calculations (`AudiobookProgress`), and duration-aware `ReadingTimerScreen` / `EditBookDialog` / `AddBookDialog`.
- **In-App Readers**: Pure-Dart EPUB reader (`EpubReaderScreen`, `EpubService`) with Light/Sepia/Night themes, cross-platform font mapping + fallback, paragraph-level resume (`EpubProgressHelper`), and `SelectionArea` **Save Quote** integration; PDF viewer (`PdfReaderScreen`).
- **Focus Timer, Soundscapes, OCR Quotes & Reminders**: OS-kill-resilient stopwatch + looping ambient WAV mixer (`AmbientSoundscapeService`, `assets/audio/`), ML Kit OCR quote scanner (`OcrQuoteScanner`), streak calculation + manual backfill (`StreakCalculator`), and local return notifications (`LendingReminderService`).
- **Analytics & Shareable Wrap-Ups**: `StatsScreen` with 6-month pages bar chart, format donut chart, annual reading goal (`YearlyGoalCard`), and `4:5` / `9:16` `3.0×` `MonthlyWrapUpCard` + `WrapUpExporter`.

### Backups, Security, Accessibility & Automation
- **Local & Cloud Backups**: Free `.rsbk` v2 Gzipped JSON snapshots (v1 backward-compatible, LWW smart merge), free `.zip` full DB + media archives (`BackupArchiveService`), RFC-4180 CSV export, and Pro Google Drive `appDataFolder` sync with SHA-256 `media_manifest.json` incremental diffing (`GoogleDriveBackupService.computeMediaSyncPlan`).
- **Monetization Security**: Ed25519 offline voucher verification (`OfflineVoucherVerifier` + `tool/voucher_cli.dart`), RevenueCat integration shell (`RevenueCatService`), `ProFeatureGate`, and `kDebugMode`-guarded 7-tap debug menu.
- **Accessibility & CI**: Semantic labels/hints/roles across 2.5D spines, props, and 3D viewer; `TextScaler.linear(2.0)` zero-overflow fixes; `.github/workflows/ci.yml` automating lint, tests, AAB, and unsigned iOS archive builds.

---

## 2. Verified Test & Performance Baseline

All checks below passed against the current codebase:
- **Static Analysis (`lib/`, `tool/`, `integration_test/`, `test_driver/`)**: `flutter analyze --fatal-infos --fatal-warnings lib/` and `dart analyze` report **0 issues**.
- **Automated Test Suite (`test/`)**: `46` test files (`45` offline suites passing **191 test cases** with `flutter test --no-pub --exclude-tags integration`, plus `1` tagged live API test `test/data/live_integrations_test.dart`).
- **Windows Desktop Scale Benchmark (`integration_test/large_library_perf_test.dart`)**: Seeded `2,000` books, `50` shelves, and `5,000` notes on `windows-x64` — measured **12.35 ms** average FTS5 query latency and **14.07 ms** build / **13.85 ms** raster average across 225 scroll frames.
- **Visual E2E & Accessibility**: **35 screenshots** verified across 12 per-screen folders via `test/presentation/full_e2e_screenshots_test.dart` (`430×932` @ `2.0x`), plus WCAG contrast, labeled tap-target, golden wrap-up, and `2.0x` Dynamic Type coverage in `test/presentation/accessibility_test.dart` and `test/presentation/wrap_up_card_test.dart`.
- **Markdown Link Integrity**: `dart run tool/check_markdown_links.dart` validates all relative asset paths and `#anchor` links cleanly.

---

## 3. Known Release Blockers & Technical Gaps

Plan these before shipping to production stores or activating GitHub Actions:

1. **Production Secrets & Store Signing Configuration**:
   - `RevenueCatService` ([`revenuecat_service.dart`](lib/data/services/revenuecat_service.dart)) needs live Play Store / App Store API keys and verified product IDs (plus store restore flow testing on real devices).
   - Generate a dedicated production Ed25519 keypair via `dart run tool/voucher_cli.dart keygen`, store the private seed securely offline, and confirm [`OfflineVoucherVerifier.defaultPublicKeyBase64`](lib/data/services/offline_voucher_verifier.dart) matches before shipping signed vouchers.
   - Wire Android upload keystore secrets and iOS provisioning profiles/certificates into [`.github/workflows/ci.yml`](.github/workflows/ci.yml) for signed Play `.aab` / App Store `.ipa` releases.
2. **Physical Mobile Device Profiling (`--profile`)**:
   - `integration_test/large_library_perf_test.dart` has been verified on `windows-x64`, not yet via `flutter drive --driver=test_driver/perf_driver.dart --target=integration_test/large_library_perf_test.dart --profile` on physical mid-range Android / iOS hardware.
3. **Remaining Low-Priority UX Polish Items**:
   - Tall narrow book spines on 2.5D shelves still ellipsize long author surnames cleanly at 1 line (e.g., `Frank Herb...`); adding responsive 2-line wrap on wider spines (`>= 44dp`) could improve scannability.
   - Android/iOS Home Screen Widget (`ShelfWidgetService` / `ReadSanctuaryWidgetProvider.kt`) updates shelf summaries; deep-link taps and multi-widget pin telemetry still need physical Android/iOS QA.

---

## 4. Next Planning Horizon (Candidate Phases 5–7)

### Phase 5 — Store Launch Readiness, Live Billing & Telemetry
- **Goal:** Prepare a signed, store-compliant `v1.3.0` release candidate for Google Play and Apple App Store.
- **Candidate Work Items:**
  - Wire platform-specific RevenueCat public SDK keys (via `--dart-define` / build flavors) and test sandbox purchase/restore flows in `lib/data/services/revenuecat_service.dart`.
  - Validate a live PR through `.github/workflows/ci.yml` (and align CI `branches` with `master`/`main`).
  - Add privacy-preserving local diagnostic crash/error log viewer & export under `SettingsBackupScreen` (no third-party tracking SDKs).
  - Run `flutter drive --profile` on physical Android & iOS devices and record baseline metrics.

### Phase 6 — Deeper EPUB/PDF Reader & Audiobook Controls
- **Goal:** Elevate in-app reading and listening sessions to compete with dedicated readers while staying 100% clean-room permissive.
- **Candidate Work Items:**
  - **Bundled Permissive Typography (`assets/fonts/`)**: Bundle an OFL/Apache serif (`Literata` or `Source Serif 4`) and dyslexic-friendly font so EPUB prose looks consistent across every OEM Android ROM without falling back to system fonts (`lib/presentation/screens/epub_reader/epub_reader_screen.dart`).
  - **Persistent Visual Text Highlights in EPUB**: Render saved `quote` records (`BookNotes` with chapter/paragraph coordinates) as inline amber/mint highlights inside `EpubReaderScreen` with tap-to-view note editing.
  - **Reread Cycles (`read_cycles` / Drift Schema v8)**: Support logging multiple dated read-throughs per book without overwriting original `finishedAt` history (`lib/data/local/tables/`, `StatsScreen`).
  - **Audiobook Sleep Timer & Media Session Controls**: Add configurable sleep timer countdown (15m/30m/end-of-chapter feel) in `ReadingTimerScreen` (`lib/data/services/ambient_soundscape_service.dart`) and optional in-app audiobook file playback controls.

### Phase 7 — Discovery, Custom Challenges & Ecosystem Bridges
- **Goal:** Expand daily retention hooks and interop for power readers.
- **Candidate Work Items:**
  - **TBR Pick-Next Roulette & Custom Reading Challenges**: Interactive "Pick From My TBR" randomizer filterable by mood/page count/format on `BookshelfScreen` / `StatsScreen`.
  - **Lending Dashboard & Overdue Filter**: Surface lent books prominently with days-out badges and quick "Mark Returned" actions (`BookDetailScreen`, `library_filter_provider.dart`).
  - **OPDS & Calibre Library Sync**: Clean-room OPDS Atom/XML feed browser (`lib/data/remote/`) to pull DRM-free EPUB/PDF libraries over local Wi-Fi or personal servers.
  - **`.rsbk` Interactive Conflict Review Sheet**: Optional diff preview sheet before applying LWW merges during `RestoreBackupService` / `GoogleDriveBackupService` restores.

---

## 5. Planning Handoff Invariants

When designing implementation plans from this roadmap, enforce these constraints:
1. Keep [`lib/domain/`](lib/domain/) free of Flutter, Drift, and Riverpod imports (`test/domain/domain_purity_test.dart`).
2. Keep `.rsbk` schema upgrades additive and backward-compatible (`BackupSerializer.currentSchemaVersion`).
3. Never commit Ed25519 private keys or store-signing secrets to source control (`OfflineVoucherVerifier`, `tool/voucher_cli.dart`).
4. Gate only non-essential cosmetics and Google Drive sync via `ProFeatureGate`; local backups, search, readers, timer, and accessibility remain **100% Free**.
5. Re-run `dart run tool/check_markdown_links.dart`, `flutter analyze --fatal-infos --fatal-warnings lib/`, and `flutter test --exclude-tags integration` at every milestone gate.
