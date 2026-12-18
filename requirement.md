# Product & System Requirements Document (`requirement.md`)

## 1. Project Overview
- **Project Name:** ReadSanctuary (formerly ShelfCraft)
- **Version:** `1.2.0+3` (`pubspec.yaml`)
- **Platforms:** Android, iOS, Windows Desktop (macOS/Linux Flutter targets supported in project scaffolding)
- **SDK:** Flutter `3.24.4` / Dart `^3.5.4`
- **Architecture:** Local-First, Offline-First Clean Architecture (MVVM with `flutter_riverpod` + `drift` SQLite v7 + FTS5)
- **Monetization Model:** Free core cataloging, readers, timer, lending reminders, `.rsbk` v2 / `.zip` / CSV exports + Fair Pro Unlock (RevenueCat / signed Ed25519 offline vouchers) gating Google Drive AppData sync, dark wall themes, `Vintage Desk Clock` prop, shelf lighting overlays, extra soundscapes, and premium wrap-up card themes.

*(See [README.md](README.md) for the user overview, [README_DEV.md](README_DEV.md) for deep technical specs, and [ROADMAP.md](ROADMAP.md) for next-phase planning.)*

---

## 2. Core Design & Differentiation Pillars
1. **Zero Forced Manual Spine Photography:** Procedural 2.5D spines derive width from `pageCount`, height from `BookFormat`, and contrasting palette colors from cover art (`palette_generator`) immediately after ISBN scan, search, or CSV import—while letting users crop real physical spines and back covers anytime.
2. **Fractional Series Support & Series Tracker:** Native `REAL` `series_index` (`#0.5`, `#1.0`, `#1.5`) keeps novellas in reading order, groups volumes inside `seriesListProvider`, computes completion %, and surfaces `nextUnread` while skipping `Finished` and `DNF`.
3. **True Local-First Ownership:** SQLite WAL database + local relative media storage + free `.rsbk` v2 snapshots, full `.zip` media archives, and CSV import/export with Last-Write-Wins (LWW) smart merge.
4. **Resilient Multi-Source Book & Public-Domain Lookup:** Dual-API ISBN/search lookup (**OpenLibrary** + **Google Books API v1**) plus free public-domain catalog search (**Standard Ebooks**, **Project Gutenberg**, **OpenLibrary/Internet Archive**).

---

## 3. Functional Requirements (Implemented Baseline v1.2.0+3)

### 3.1 Book Intake, Deduplication & Library Organization
- **FR-1 (Search & Free Classics):** Search books by Title, Author, or ISBN (`OpenLibraryApi` + `GoogleBooksApi`) and browse/download public-domain EPUBs/PDFs (`FreeBookService`).
- **FR-2 (Barcode Scanner):** Rapid Single and Batch ISBN-10/ISBN-13 barcode scanning (`BarcodeScannerScreen` / `mobile_scanner`) with target shelf assignment.
- **FR-3 (Duplicate Detection):** Check normalized ISBN-13 (converting ISBN-10 via EAN-13 check digit) and normalized `(title, author)` in `BookDuplicateDetector` / `BookDao.findDuplicateBook` across barcode scanning, search, manual add, and CSV import (`CsvDuplicateStrategy.skip` / `flag` / `allow`).
- **FR-4 (Multi-Format Support):** Support `hardcover`, `paperback`, `ebook`, and `audiobook`, with first-class `hh:mm` (`totalDurationMinutes`, `listenedDurationMinutes`, `AudiobookProgress`) in forms, detail view, and reading timer.
- **FR-5 (Reading Statuses & Lending Reminders):** Support `tbr`, `reading`, `finished`, `dnf`, and `lent`. Setting status to `lent` schedules a local notification at `lentAt + remindAfterDays` (`LendingReminderService` + `flutter_local_notifications`), canceled automatically when status changes or book is deleted.
- **FR-6 (CSV Migration):** Parse Goodreads (including `="978..."` formula-escaped ISBNs), StoryGraph, and generic CSVs with duplicate handling and export back to RFC-4180 CSV.
- **FR-7 (First-Run Onboarding):** Display a 3-action onboarding card on empty launch (`Import Goodreads/StoryGraph`, `Scan Your First Shelf`, `Browse Free Classics`) that hides automatically once ≥ 1 book exists.

### 3.2 2.5D Virtual Bookshelf, 3D Viewer & Series Tracker
- **FR-8 (Shelf Display Modes):** Switch books on shelves between **Spine**, **Front Cover**, and **Stacked** views; toggle full-library views between **2.5D Shelves**, **Cover Grid**, **List View**, and **Series Tracker**.
- **FR-9 (Procedural & Custom Spines):** Compute spine geometry from page count & format, extract palette colors, composite 5-stop cylindrical gradients, and support custom cropped spine/back-cover images (`SpineCropperScreen`).
- **FR-10 (Shelf Styling, Lighting & Props):** Customize wood grains, wall backdrops, optional `ShelfLightingStyle` overlays (`warm_sconce`, `fairy_lights`, `moonlight`), built-in props, spacer gaps, and custom transparent/photo prop uploads (`CustomPropsService`) with horizontal drag reordering.
- **FR-11 (Interactive 6-Face 3D Book Viewer):** Render an interactive pan/pinch/auto-orbit 3D book with front/spine/back/paper-edge geometry, camera preset pills, sub-rating display, ISBN barcode, silk bookmark ribbon, and `Semantics` labels/hints.
- **FR-12 (Shareable Wrap-Up & Shelf Exports):** Export `MonthlyWrapUpCard` (`4:5` and `9:16`, 6-tile cap, `Classic Cream` / `Midnight Academia` / `Gilded Library` themes) and high-res shelf snapshots at `3.0×` via `RepaintBoundary` (`WrapUpExporter`).

### 3.3 Built-In Readers, Active Reading & Habits
- **FR-13 (Pure-Dart EPUB Reader):** Parse `.epub` archives offline (`EpubService`), switch Light/Sepia/Night themes and Serif/Sans/Monospace fonts with cross-platform fallback, resume by `lastReadPage` (1-based chapter) + `lastReadParagraphIndex` (`EpubProgressHelper`), and save quotes from selected text via `SelectionArea` (`Save Quote`).
- **FR-14 (In-App PDF Reader):** Open attached local/downloaded PDFs (`PdfReaderScreen`) with page progress persistence.
- **FR-15 (Focus Timer & Soundscapes):** Persist reading stopwatch across OS kills (`SharedPreferences`), support page-based and audiobook `hh:mm` sessions, and mix looping ambient audio tracks (`AmbientSoundscapeService` + `assets/audio/*.wav`).
- **FR-16 (OCR Quote Scanner & Granular Sub-Ratings):** Capture page quotes via `google_mlkit_text_recognition` (`OcrQuoteScanner`) and rate in `0.25` increments plus Plot/Characters/Writing/Pacing sub-ratings.
- **FR-17 (Streaks, Stats & One-Tap FTS5 Rebuild):** Compute current/longest reading streaks with manual date backfill, display 6-month progress & format charts, and repair full-text search via one-tap `BookDao.rebuildFtsIndex()` in Settings.

### 3.4 Storage, Backups, Security & Accessibility
- **FR-18 (Local SQLite + Relative Media Storage):** Store all structured records in Drift (`AppDatabase` v7) and store covers, custom spines, back covers, eBooks, and custom props relative to `<AppDocs>/media/`.
- **FR-19 (Free Portable `.rsbk` v2 & `.zip` Backups):** Export and restore Gzipped `.rsbk` `schema_version: 2` snapshots (backward-compatible with v1, preserving all Schema v7 fields across LWW merge) and full `.zip` DB + media archives free for all users.
- **FR-20 (Incremental Google Drive Sandbox Sync - Pro):** Diff local vs. remote `media_manifest.json` SHA-256 hashes (`GoogleDriveBackupService.computeMediaSyncPlan`) and sync `appDataFolder` snapshots honoring `includeEbooks`.
- **FR-21 (Ed25519 Voucher Verification & Debug Guard):** Verify offline Pro vouchers (`RS1.<payload>.<signature>`) using an embedded Ed25519 public key (`OfflineVoucherVerifier` + `tool/voucher_cli.dart`) with zero hardcoded promo codes; restrict 7-tap debug toggles strictly to `kDebugMode`.
- **FR-22 (Accessibility & Dynamic Type):** Provide descriptive `Semantics` labels/hints/roles across interactive 2.5D spines, props, and 3D viewer controls, maintain WCAG AA text contrast and labeled tap targets, and render key screens without overflow at `TextScaler.linear(2.0)`.

---

## 4. Database Schema Specification (Drift Schema v7)

- **`books`**: UUID PK, `isbn13`, `title`, `subtitle`, `description`, `publisher`, `publish_year`, `authors` (JSON array), `page_count`, `format`, `status`, `finished_at`, `series_name`, `series_index` (`REAL`), `cover_path`, `back_cover_path`, `custom_spine_path`, `pdf_path`, `last_read_page`, `last_read_paragraph_index`, `total_duration_minutes`, `listened_duration_minutes`, `lent_at`, `remind_after_days`, `spine_color_hex`, `spine_text_hex`, `rating` + 4 sub-ratings, `last_read_at`, `created_at`, `updated_at`, `deleted_at`.
- **`shelves`**: UUID PK, `name`, `wood_theme_id`, `wall_theme_id`, `sort_order`, `created_at`, `updated_at`, `deleted_at`.
- **`shelf_items`**: UUID PK, `shelf_id` FK (`CASCADE`), `item_type` (`book`, `prop`, `gap`), `book_id` FK (`CASCADE`), `prop_asset_id`, `display_mode`, `position_index`.
- **`book_shelves`**: Join table linking `book_id` + `shelf_id` (`CASCADE`) for multi-shelf assignments.
- **`reading_sessions`**: UUID PK, `book_id` FK (`CASCADE`), `start_time`, `duration_seconds`, `start_page`, `end_page`.
- **`book_notes`**: UUID PK, `book_id` FK (`CASCADE`), `note_type` (`quote`, `thought`, `character`), `content`, `page_number`, `created_at`.
- **`books_fts`**: FTS5 virtual table (`porter unicode61`) indexing `title`, `authors`, `description`, and `notes` via triggers and `BookDao.rebuildFtsIndex()`.

*(Exact SQL DDL and migrations `v1 -> v7` are documented in [README_DEV.md](README_DEV.md#schema-definition-schema-v7).)*

---

## 5. Non-Functional & Compliance Requirements
- **NFR-1 (Scale & Frame Budget):** With `2,000` books, `50` shelves, and `5,000` notes, FTS5 queries execute `< 50 ms` (measured **12.35 ms** avg on Windows Desktop) and scroll build/raster frame times stay `< 16 ms` avg (measured **14.07 ms / 13.85 ms** across 225 frames in `integration_test/large_library_perf_test.dart`).
- **NFR-2 (Clean-Room Permissive Dependencies):** Zero GPL code or dependencies; only MIT, BSD, or Apache-2.0 packages.
- **NFR-3 (Offline First & Anti-Lock-In):** Core cataloging, reading, timer, search, and full `.rsbk`/`.zip`/CSV portability work 100% offline.
