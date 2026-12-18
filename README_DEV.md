# ReadSanctuary — Developer & Architecture Manual

> **Comprehensive technical architecture, engineering specifications, database design, algorithms, security tooling, and contribution guidelines for ReadSanctuary.**

[![Flutter Version](https://img.shields.io/badge/Flutter-3.24%2B-02569B?logo=flutter)](https://flutter.dev)
[![Dart Version](https://img.shields.io/badge/Dart-3.5%2B-0175C2?logo=dart)](https://dart.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20Architecture%20%2F%20MVVM-informational)](lib/app.dart)
[![Database](https://img.shields.io/badge/Database-Drift%20(SQLite)%20v7%20%2B%20FTS5-blue)](lib/data/local/database.dart)
[![State Management](https://img.shields.io/badge/State-Flutter%20Riverpod%202.x-teal)](https://riverpod.dev)
[![User Guide](https://img.shields.io/badge/Documentation-User%20README-green)](README.md)

*(Project History: This repository originated under the working name **ShelfCraft** and was later rebranded across the application UI, Android/iOS manifests, and documentation to **ReadSanctuary**. Legacy `SharedPreferences` keys prefixed with `shelfcraft_` remain preserved for backward-compatible upgrades.)*

---

## Navigation
- **Users:** For user instructions, features, Free vs. Pro overview, and quickstart, see [**User Guide (README.md)**](README.md).
- **Planning & Next Phases:** For shipped feature inventory, release gaps, and candidate Phases 5–7 epics, see [**Product Roadmap (ROADMAP.md)**](ROADMAP.md), [**Requirements (requirement.md)**](requirement.md), and [**Completed Plan History (plan.md)**](plan.md).
- **Engineers:** Developing, modifying, or testing ReadSanctuary? You are in the right place.

---

## Table of Contents
1. [Architecture & Design Principles](#architecture--design-principles)
2. [Codebase Directory Structure](#codebase-directory-structure)
3. [Database Architecture & Drift Specifications](#database-architecture--drift-specifications)
   - [Schema Definition (Schema v7)](#schema-definition-schema-v7)
   - [Architectural Schema Decisions](#architectural-schema-decisions)
   - [Data Access Objects (DAOs) & Reactive Streams](#data-access-objects-daos--reactive-streams)
4. [Deep Dives: Key Systems & Algorithms](#deep-dives-key-systems--algorithms)
   - [1. Procedural 2.5D Spine Engine & Lighting Shaders](#1-procedural-25d-spine-engine--lighting-shaders)
   - [2. In-App Pure-Dart EPUB Reader Architecture](#2-in-app-pure-dart-epub-reader-architecture)
   - [3. Audiobook Progress & Granular Sub-Ratings](#3-audiobook-progress--granular-sub-ratings)
   - [4. Lending Reminders & Android Home Screen Widget](#4-lending-reminders--android-home-screen-widget)
   - [5. Dual-API Book Lookup, Free eBooks & Duplicate Detection](#5-dual-api-book-lookup-free-ebooks--duplicate-detection)
   - [6. Clean-Room CSV Import & Export Engine](#6-clean-room-csv-import--export-engine)
   - [7. Image Storage & Relative Path Contract](#7-image-storage--relative-path-contract)
   - [8. Focus Reading Timer, Ambient Soundscapes & Streaks](#8-focus-reading-timer-ambient-soundscapes--streaks)
   - [9. Backup Archiver, .rsbk v2 & Incremental Media Sync](#9-backup-archiver-rsbk-v2--incremental-media-sync)
   - [10. RevenueCat & Ed25519 Offline Voucher Entitlement Engine](#10-revenuecat--ed25519-offline-voucher-entitlement-engine)
5. [Local Development & Environment Setup](#local-development--environment-setup)
6. [Testing, Stress Benchmarks & Accessibility](#testing-stress-benchmarks--accessibility)
7. [Licensing & Clean-Room Compliance](#licensing--clean-room-compliance)
8. [Contribution Guidelines & Coding Standards](#contribution-guidelines--coding-standards)

---

## Architecture & Design Principles

ReadSanctuary is architected as an **Offline-First, Local-First, Clean Architecture** mobile application using Flutter and Dart.

```mermaid
flowchart TD
    subgraph Presentation ["Presentation Layer (Flutter + Riverpod)"]
        UI[Screens & Widgets]
        VM[Riverpod Providers / StateNotifiers]
        Grid[Library Grid, Series Tracker & Filter State]
        EPUB[In-App EPUB & PDF Readers]
        WrapUp[MonthlyWrapUpCard & WrapUpExporter]
    end

    subgraph Domain ["Domain Layer (100% Pure Dart)"]
        Entities[BookEntity, ShelfEntity, ShelfItemEntity, ReadingSessionEntity, BookNoteEntity]
        Models[BookMetadata, AudiobookProgress]
        RepoInterfaces[Repository & Metadata Source Interfaces]
    end

    subgraph Data ["Data Layer"]
        Repos[Repository Implementations]
        DAOs[BookDao, ShelfDao, SessionDao - Drift v7 + FTS5]
        Duplicate[BookDuplicateDetector]
        BackupEngine[BackupSerializer v2, RestoreBackupService, BackupArchiveService]
        DriveSync[GoogleDriveBackupService & MediaManifest SHA-256 Diff]
        Security[OfflineVoucherVerifier & ProUserNotifier]
    end

    UI --> VM
    VM --> Repos
    Repos --> DAOs
    DAOs --> Duplicate
    VM --> BackupEngine
    VM --> DriveSync
    VM --> Security
    Repos --> Entities
    RepoInterfaces --> Entities
```

### Core Architectural Pillars
1. **Separation of Concerns:**
   - **`core/`**: Constants, Material 3 & shelf themes, `ColorExtractor`, `CoverCacheManager`, `ImageStorageHelper`, `Formatters`, and `StreakCalculator`.
   - **`data/`**: Drift SQLite schemas (`AppDatabase` v7), DAOs, `EpubService`, REST clients, `OfflineVoucherVerifier`, `LendingReminderService`, `AmbientSoundscapeService`, `.rsbk` v2 & `.zip` backup engines.
   - **`domain/`**: Pure Dart entities, `AudiobookProgress`, and repository/source abstractions with zero Flutter or Drift imports.
   - **`presentation/`**: Flutter screens, custom painters, 2.5D/3D book widgets, Riverpod providers (`filteredBooksProvider`, `seriesListProvider`).
2. **Local-First Data Ownership:** All structured data operations read from and write to SQLite via Drift.
3. **60/120 FPS Rendering Budget:** Complex widgets (`BookSpine25DWidget`, `WoodenShelfRow`) are isolated inside `RepaintBoundary`.

---

## Codebase Directory Structure

```text
lib/
├── app.dart                                # ReadSanctuaryApp bottom navigation shell
├── main.dart                               # Application bootstrap & ProviderScope
├── core/
│   ├── constants/                          # BookFormat, ReadingStatus, ShelfPropItem
│   ├── errors/                             # Failure domain classes
│   ├── theme/                              # AppColors, AppTheme, ShelfThemes, ShelfLightingStyle
│   └── utils/                              # ColorExtractor, CoverCacheManager, Formatters, ImageStorageHelper, StreakCalculator
├── data/
│   ├── backup/                             # BackupSerializer (v2), BackupDeserializer, RestoreBackupService
│   ├── local/
│   │   ├── database.dart                   # Drift AppDatabase (Schema v7 + FTS5)
│   │   ├── duplicate_detector.dart         # BookDuplicateDetector (ISBN-10/13 + normalized title/author)
│   │   ├── stress_seed.dart                # LargeLibrarySeeder (2,000 books / 50 shelves / 5,000 notes)
│   │   ├── daos/                           # BookDao, ShelfDao, SessionDao
│   │   ├── mappers/                        # Entity <-> Drift Companion mappers
│   │   └── tables/                         # Books, BookNotes, BookShelves, ReadingSessions, ShelfItems, Shelves
│   ├── remote/                             # BookLookupService, MetadataAggregatorService, FreeBookService, GoogleBooksApi, OpenLibraryApi
│   ├── repositories/                       # Repository implementations
│   └── services/                           # AmbientSoundscapeService, BackupArchiveService, CsvImportService, CustomPropsService, EpubService,
│                                           # GoogleDriveBackupService, LendingReminderService, OfflineVoucherVerifier, RevenueCatService, ShelfWidgetService
├── domain/                                 # 100% Pure Dart Layer
│   ├── entities/                           # BookEntity, BookNoteEntity, ReadingSessionEntity, ShelfEntity, ShelfItemEntity
│   ├── models/                             # BookMetadata, AudiobookProgress
│   ├── repositories/                       # Abstract repository contracts
│   └── sources/                            # BookMetadataSource
└── presentation/
    ├── providers/                          # filteredBooksProvider, libraryFilterProvider, seriesListProvider, providers, repository_providers, sources_providers
    ├── screens/
    │   ├── bookshelf/                      # BookshelfScreen, LibraryGridView, WoodenShelfRow, ShelfSection, OnboardingCtaCard, ManageShelvesScreen
    │   ├── book_detail/                    # BookDetailScreen, EditBookDialog, OcrQuoteScanner
    │   ├── book_search/                    # BookSearchScreen
    │   ├── epub_reader/                    # EpubReaderScreen, EpubProgressHelper
    │   ├── pdf_reader/                     # PdfReaderScreen
    │   ├── scanner/                        # BarcodeScannerScreen
    │   ├── settings_backup/                # SettingsBackupScreen, GiftRedeemDialog, ProPaywallSheet
    │   ├── spine_cropper/                  # SpineCropperScreen
    │   ├── stats/                          # StatsScreen, YearlyGoalCard, MonthlyWrapUpCard, WrapUpExporter
    │   └── timer/                          # ReadingTimerScreen, LogManualSessionDialog
    └── widgets/                            # CoverImageCard, ShelfHomeWidgetView
tool/
├── voucher_cli.dart                        # Offline Ed25519 keygen, sign, and verify CLI
├── generate_soundscapes.dart               # Procedural offline ambient WAV loop generator
└── check_markdown_links.dart               # Relative link & anchor validator for root Markdown docs
integration_test/
└── large_library_perf_test.dart            # 2,000-book FTS5 & frame-timing integration benchmark
test_driver/
└── perf_driver.dart                        # Flutter Driver entrypoint for profile benchmarks
.github/workflows/
└── ci.yml                                  # Strict analyze, coverage test run, Android AAB & unsigned iOS archive jobs
```

---

## Database Architecture & Drift Specifications

### Schema Definition (Schema v7)

`AppDatabase` uses **Drift** on top of SQLite with WAL mode and SQLite FTS5 full-text search:

```sql
-- Schema Version 7
CREATE TABLE books (
  id TEXT NOT NULL,
  isbn13 TEXT NULL,
  title TEXT NOT NULL,
  subtitle TEXT NULL,
  description TEXT NULL,
  publisher TEXT NULL,
  publish_year TEXT NULL,
  authors TEXT NOT NULL,
  page_count INTEGER NOT NULL DEFAULT 250,
  format TEXT NOT NULL DEFAULT 'paperback',
  status TEXT NOT NULL,
  finished_at INTEGER NULL,
  series_name TEXT NULL,
  series_index REAL NULL,
  cover_path TEXT NULL,
  back_cover_path TEXT NULL,
  custom_spine_path TEXT NULL,
  pdf_path TEXT NULL,
  last_read_page INTEGER NOT NULL DEFAULT 1,
  last_read_paragraph_index INTEGER NULL,   -- Schema v7: 0-based EPUB paragraph resume index
  total_duration_minutes INTEGER NULL,      -- Schema v7: Audiobook total duration (minutes)
  listened_duration_minutes INTEGER NULL,   -- Schema v7: Audiobook listened duration (minutes)
  lent_at INTEGER NULL,                     -- Schema v7: Unix epoch ms when book was lent out
  remind_after_days INTEGER NULL,           -- Schema v7: Days after lent_at to fire local reminder
  spine_color_hex INTEGER NOT NULL,
  spine_text_hex INTEGER NOT NULL,
  rating REAL NULL,
  rating_plot REAL NULL,
  rating_characters REAL NULL,
  rating_writing REAL NULL,
  rating_pacing REAL NULL,
  last_read_at INTEGER NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  deleted_at INTEGER NULL,
  PRIMARY KEY (id)
);

CREATE VIRTUAL TABLE books_fts USING fts5(
  book_id UNINDEXED,
  title,
  authors,
  description,
  notes,
  tokenize='porter unicode61'
);
```

### Architectural Schema Decisions
1. **Additive Migrations (`onUpgrade`):**
   - `from < 2`: `pdf_path`, `last_read_page`
   - `from < 3`: `rating_plot`, `rating_characters`, `rating_writing`, `rating_pacing`
   - `from < 4`: `finished_at`, `description`, `publisher`, `publish_year` + query indices
   - `from < 5`: `back_cover_path`
   - `from < 6`: `last_read_at`, `deleted_at`, `shelves` timestamps, `book_shelves`, `books_fts` virtual table & sync triggers
   - `from < 7`: `last_read_paragraph_index`, `total_duration_minutes`, `listened_duration_minutes`, `lent_at`, `remind_after_days`
2. **SQLite Pragmas:**
   - `PRAGMA foreign_keys = ON;` enforced in `MigrationStrategy.beforeOpen`.
   - `PRAGMA wal_checkpoint(FULL);` executed in `AppDatabase.checkpointWal()` before `.rsbk` or `.zip` export.
3. **One-Tap FTS5 Index Rebuild (`BookDao.rebuildFtsIndex`):**
   Clears `books_fts`, repopulates rows from `books` and `book_notes`, runs `INSERT INTO books_fts(books_fts) VALUES('rebuild');`, and calls `markTablesUpdated({books})` inside a single transaction.

### Data Access Objects (DAOs) & Reactive Streams
* **`BookDao`**: `watchAllBooks`, `watchSearchBooksFts`, `searchBooksFts`, `rebuildFtsIndex`, `updateBookEpubProgress`, `insertBookNote`, `findDuplicateBook`, `watchBooksBySeries`.
* **`ShelfDao`**: `watchAllShelves`, `watchItemsWithBooksForShelf`, `moveShelfItem`, `reorderShelfItems`.
* **`SessionDao`**: `watchSessionsForBook`, `watchNotesForBook`, `watchBookmarksForBook`.

---

## Deep Dives: Key Systems & Algorithms

### 1. Procedural 2.5D Spine Engine & Lighting Shaders
`BookSpine25DWidget` calculates spine width `(pageCount.clamp(80, 1200) / 14.0).clamp(26.0, 62.0)` and height from `BookFormat`, applies `ColorExtractor` contrast typography, and composites a 5-stop cylindrical `LinearGradient`. `WoodenShelfRow` supports optional `ShelfLightingStyle` overlays (`warm_sconce`, `fairy_lights`, `moonlight`) gated by `ProFeatureGate`.

### 2. In-App Pure-Dart EPUB Reader Architecture
`EpubService` unpacks `.epub` archives natively using `archive` + `xml`. `EpubReaderScreen` tracks top visible paragraph index via `EpubProgressHelper` (`WidgetsBindingObserver` + `ScrollController` + `GlobalKey` viewport geometry) and wraps each chapter `ListView.builder` inside `SelectionArea` with a **Save Quote** context menu action persisted via `BookDao.insertBookNote`.

### 3. Audiobook Progress & Granular Sub-Ratings
`AudiobookProgress` (`lib/domain/models/audiobook_progress.dart`) computes clamped `listenedDurationMinutes / totalDurationMinutes` ratios and parses/formats `hh:mm` strings for `BookEntity.progress`, `EditBookDialog`, `AddBookDialog`, and `ReadingTimerScreen`.

### 4. Lending Reminders & Android Home Screen Widget
`LendingReminderService` hashes each `book.id` deterministically (32-bit FNV-1a masked to 31 bits) and uses `flutter_local_notifications` (`zonedSchedule`) at `lentAt + remindAfterDays` when status is `lent`, calling `cancel(id)` on status change or deletion.

### 5. Dual-API Book Lookup, Free eBooks & Duplicate Detection
`BookLookupService` and `MetadataAggregatorService` combine `GoogleBooksApi` and `OpenLibraryApi`. `BookDuplicateDetector` converts ISBN-10 to canonical ISBN-13 (with EAN-13 check digit calculation) and compares normalized `(title, author)` pairs across `BarcodeScannerScreen`, `BookSearchScreen`, `AddBookDialog`, and `CsvImportService`.

### 6. Clean-Room CSV Import & Export Engine
`CsvImportService` parses Goodreads (`="978..."` Excel formulas), StoryGraph, and generic CSVs, supporting `CsvDuplicateStrategy.skip`, `flag`, and `allow` with user prompt confirmation in `SettingsBackupScreen`.

### 7. Image Storage & Relative Path Contract
`ImageStorageHelper` stores media strictly relative to `<ApplicationDocumentsDirectory>/media/`.

### 8. Focus Reading Timer, Ambient Soundscapes & Streaks
`ReadingTimerScreen` persists stopwatch state in `SharedPreferences` across OS kills, tracks audiobook `hh:mm` sessions when `format == 'audiobook'`, and integrates `AmbientSoundscapeService` (`audioplayers`) looping `assets/audio/*.wav` tracks (`rain.wav` free; `fireplace.wav`, `library.wav`, `forest_wind.wav` Pro).

### 9. Backup Archiver, .rsbk v2 & Incremental Media Sync
`BackupSerializer` exports `schema_version: 2` `.rsbk` Gzipped JSON snapshots preserving all Schema v7 fields across LWW `RestoreBackupService` merges while staying backward-compatible with `schema_version: 1` backups. `GoogleDriveBackupService.computeMediaSyncPlan` diffs local vs. remote `media_manifest.json` SHA-256 digests (`toUpload`, `toDownload`, `unchanged`, `skippedEbooks`) honoring `includeEbooks`.

### 10. RevenueCat & Ed25519 Offline Voucher Entitlement Engine
`ProUserNotifier` and `OfflineVoucherVerifier` verify `RS1.<base64url_payload>.<base64url_sig>` tokens using `Ed25519` (`package:cryptography`). Only the public key is shipped in `OfflineVoucherVerifier`; private signing keys remain offline in `tool/voucher_cli.dart`. Legacy hardcoded promo codes and pattern prefixes have been removed. The 7-tap version footer in `SettingsBackupScreen` restricts debug toggles to `kDebugMode`, opening only `GiftRedeemDialog` in release builds.

---

## Local Development & Environment Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze lib/
flutter test
```

Generating and signing offline Pro vouchers locally:
```bash
dart run tool/voucher_cli.dart keygen
dart run tool/voucher_cli.dart sign --private-key <BASE64_SEED> --id club-2026 --days 365
```

---

## Testing, Stress Benchmarks & Accessibility

* **Unit, DAO, Service, Golden & Widget Tests (`45` offline test suites, `191` test cases):**
  `flutter test --coverage --exclude-tags integration` (plus `@Tags(['integration'])` network API smoke tests in `test/data/live_integrations_test.dart`).
* **Documentation Integrity Check:** `dart run tool/check_markdown_links.dart` validates all relative file/image links and `#anchor` slugs across all root Markdown documents.
* **Large-Library Stress Test:** Deterministic 2,000-book / 50-shelf / 5,000-note seeder (`lib/data/local/stress_seed.dart`) exercised by `integration_test/large_library_perf_test.dart`. Executed on `windows-x64` (`flutter test -d windows integration_test/large_library_perf_test.dart`) achieving **12.35 ms** avg FTS5 query latency and **14.07 ms** build / **13.85 ms** raster frame averages across 225 scroll frames (with `test_driver/perf_driver.dart` ready for `flutter drive --profile`).
* **Accessibility & Dynamic Type Audit:** `test/presentation/accessibility_test.dart` verifies `textContrastGuideline`, `labeledTapTargetGuideline`, semantics on `BookSpine25DWidget`, `Interactive3dBookViewer`, and `ShelfPropWidget`, and `TextScaler.linear(2.0)` zero-overflow rendering across primary screens.
* **CI/CD Automation (`.github/workflows/ci.yml`):** Automates `flutter pub get`, `dart run tool/check_markdown_links.dart`, `flutter analyze --fatal-infos --fatal-warnings lib/`, `flutter test --coverage --exclude-tags integration`, and tagged `v*` Android App Bundle (`.aab`) + unsigned iOS `.xcarchive` builds. *(Note: ensure `/test/` is untracked from `.gitignore` before relying on remote GitHub Actions test execution.)*

---

## Licensing & Clean-Room Compliance

* **Clean-Room Guarantee:** ReadSanctuary does not incorporate or derive code from GPL-licensed software.
* **Allowed Dependencies:** Only permissive open-source licenses (**MIT**, **BSD-2-Clause**, **BSD-3-Clause**, **Apache-2.0**).

---

## Contribution Guidelines & Coding Standards

1. Keep `lib/domain/` 100% pure Dart (zero Flutter or Drift imports).
2. Store only relative paths under `<AppDocs>/media/` in SQLite.
3. Wrap heavy painted widgets in `RepaintBoundary`.
4. Ensure `flutter analyze lib/` and `flutter test` pass with zero warnings/errors.
