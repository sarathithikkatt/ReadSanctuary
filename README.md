# ReadSanctuary

> **A tactile, local-first 2.5D/3D visual bookshelf, built-in eBook (EPUB & PDF) reader, audiobook tracker, and personal reading companion—designed so your library belongs to you.**

[![Flutter](https://img.shields.io/badge/Framework-Flutter-02569B?logo=flutter)](https://flutter.dev)
[![Dart SDK](https://img.shields.io/badge/Dart-%5E3.5.4-0175C2?logo=dart)](pubspec.yaml)
[![Version](https://img.shields.io/badge/Version-1.3.0%2B4-teal)](pubspec.yaml)
[![Storage](https://img.shields.io/badge/Storage-Local%20SQLite%20%2B%20FTS5-success)](README_DEV.md)
[![Developer Guide](https://img.shields.io/badge/Docs-Developer%20Manual-orange)](README_DEV.md)
[![Roadmap](https://img.shields.io/badge/Docs-Product%20Roadmap-purple)](ROADMAP.md)

---

## Table of Contents
- [What ReadSanctuary Is](#what-readsanctuary-is)
- [Why Readers Choose ReadSanctuary](#why-readers-choose-readsanctuary)
- [Visual Overview](#visual-overview)
- [Key Benefits & Features](#key-benefits--features)
- [Free vs. Pro](#free-vs-pro)
- [Quickstart](#quickstart)
- [Documentation & Roadmap](#documentation--roadmap)

---

## What ReadSanctuary Is

**ReadSanctuary** is an **offline-first, local-first visual book tracker, library organizer, and eBook/PDF reader** stored entirely on your device. No accounts, no ads, and no cloud lock-in.

1. **Curate visually:** Display your collection on customizable 2.5D wooden shelves (with proportional spines, custom spine/sprayed-edge crops, face-out covers, ambient shelf lighting, and decorative props) or switch in one tap to a Cover Grid, List, or Series Tracker view.
2. **Inspect physically:** Open any volume in an interactive 6-face 3D book viewer with realistic thickness, paper-edge striations, custom back covers, and a silk bookmark ribbon.
3. **Catalog effortlessly:** Add books with single or rapid batch ISBN barcode scanning, automatic online metadata lookup, duplicate detection, Goodreads/StoryGraph CSV import, or free public-domain eBooks.
4. **Track every format:** Read `.epub` and `.pdf` files directly inside the app with paragraph-level resume and text-selection quote saving, log print sessions with a background-resilient timer and ambient soundscapes, or track audiobook progress in `hh:mm`.
5. **Share & own your data:** Export monthly or yearly reading wrap-up cards, back up your entire library for free via `.rsbk` snapshots, `.zip` archives, or CSV, or sync incrementally to your personal Google Drive AppData sandbox.

---

## Why Readers Choose ReadSanctuary

| Frustration with Other Book Apps | How ReadSanctuary Solves It |
| :--- | :--- |
| **Blank rectangles or manual spine photography** | **Procedural 2.5D spines** derive width from page count, height from format, and palette + contrast lettering from cover art automatically—while letting you crop real edition spines anytime. |
| **Disconnected tools for reading, quotes & stats** | **Unified local sanctuary** combines in-app EPUB/PDF readers, focus timer with ambient soundscapes, on-device OCR quote capture, 0.25-star sub-ratings, and habit streaks. |
| **Broken novella ordering & rigid shelves** | **Decimal series indexing** (`#0.5`, `#1`, `#1.5`) keeps novellas in reading order, highlights your next unread entry, and lets books live across multiple shelves. |
| **Subscriptions holding your library hostage** | **100% local SQLite + free open exports** (`.rsbk`, `.zip`, CSV) keep your catalog, notes, and files portable forever—even offline. |

---

## Visual Overview

| Onboarding Empty State | 2.5D Wooden Bookshelf & Props | Series Tracker View |
| :---: | :---: | :---: |
| ![First-Run Onboarding](screenshots/01_bookshelf_3d/01_empty_shelf.png) | ![Populated 2.5D Shelves](screenshots/01_bookshelf_3d/02_populated_shelves.png) | ![Series Tracker View](screenshots/02_library_grid_and_filter/06_series_tracker_view.png) |

| Library Grid & Live Filter | Interactive 3D Book Viewer | Book Detail & Sub-Ratings |
| :---: | :---: | :---: |
| ![Library Grid View](screenshots/02_library_grid_and_filter/01_library_grid_view.png) | ![3D Book Viewer](screenshots/04_3d_book_viewer/01_3d_front_angle.png) | ![Book Detail Overview](screenshots/03_book_detail/01_book_detail_overview.png) |

| In-App EPUB Reader | Active Focus Timer | Stats & Shareable Wrap-Up |
| :---: | :---: | :---: |
| ![EPUB Reader Screen](screenshots/12_reader/01_epub_reader_screen.png) | ![Focus Reading Timer](screenshots/08_reading_timer/01_reading_timer_active.png) | ![Monthly Wrap-Up Card](screenshots/09_stats_screen/03_monthly_wrap_up_card.png) |

| Search & Free Classics | Settings & Free Backups | Ed25519 Voucher Redemption |
| :---: | :---: | :---: |
| ![Book Search Results](screenshots/05_search_and_free_books/02_search_results.png) | ![Settings and Backup](screenshots/10_settings_and_backup/01_settings_backup_overview.png) | ![Redeem Signed Voucher](screenshots/10_settings_and_backup/03_gift_redeem_dialog.png) |

| TBR Pick-Next Roulette | Audiobook & Sleep Timer | Lending Dashboard |
| :---: | :---: | :---: |
| ![TBR Pick-Next Roulette](screenshots/01_bookshelf_3d/10_tbr_roulette_sheet.png) | ![Audiobook Player and Sleep Timer](screenshots/08_reading_timer/03_audiobook_player_and_sleep_timer.png) | ![Lending Dashboard](screenshots/07_manage_shelves/03_lending_dashboard.png) |

| EPUB Highlight & Note Editor | OPDS / Calibre Catalog | .rsbk Backup Conflict Review |
| :---: | :---: | :---: |
| ![EPUB Highlight Editor](screenshots/12_reader/02_epub_highlight_editor_sheet.png) | ![OPDS Catalog Browser](screenshots/05_search_and_free_books/03_opds_browser_screen.png) | ![RSBK Conflict Review Sheet](screenshots/10_settings_and_backup/04_rsbk_conflict_review_sheet.png) |

---

## Key Benefits & Features

* **Tactile 2.5D Shelves & 3D Book Viewer:** Customize four natural wood finishes, cozy wall backdrops, optional shelf lighting overlays, built-in or user-uploaded props, and drag-and-drop shelf layouts—plus long-press any book for full 360° 3D inspection with custom front/back cover support.
* **First-Run 3-Action Onboarding:** Start immediately on launch with one-tap routes to import a Goodreads/StoryGraph CSV, batch-scan physical shelves via ISBN barcode, or browse free public-domain classics.
* **Dedicated Series Tracker, TBR Roulette & Reread Cycles:** Track fractional novellas (`#0.5`, `#1.5`), jump straight to your next unread volume (automatically skipping finished and DNF entries), spin **TBR Pick-Next Roulette** filtered by mood, length, or format, attach/play audiobooks (`hh:mm`), and log reread cycles without overwriting your original finish date.
* **Built-In EPUB/PDF Readers & OPDS / Calibre Sync:** Enjoy Light, Sepia, and OLED Night reading themes, bundled `Literata` Serif and `AtkinsonHyperlegible` Accessible typography, paragraph-level resume across sessions, persistent inline amber/mint EPUB **Save Quote** highlights with tap-to-edit annotations, and direct downloads from local Calibre or public OPDS catalogs.
* **Focus Timer, Sleep Timer, Lending Dashboard & Custom Challenges:** Stay in the zone with an OS-kill-resilient reading timer and ambient soundscape mixer with sleep-timer fade-out (`15m`/`30m`/`45m`/`60m`/`End of Track`), track lent books & overdue returns in **Lending Dashboard** with one-tap **Mark Returned** + local return notifications, build **Custom Reading Challenges** by books/pages/minutes, track daily streaks with retroactive backfill, rebuild FTS5 search indexes in one tap, and share `4:5` / `9:16` (`3.0x`) reading wrap-up cards.
* **Duplicate Protection & Instant Search:** Warn before creating duplicate ISBN-13 / ISBN-10 or normalized `(title, author)` entries during barcode scans, online/OPDS searches, manual entry, or Goodreads/StoryGraph CSV imports, and search titles, authors, blurbs, and quotes instantaneously via SQLite FTS5.
* **Accessible, Private & Open-Backup First:** Supports WCAG contrast guidelines, screen-reader `Semantics` across 2.5D/3D shelves and props, `2.0x` Dynamic Type scaling, local privacy-preserving **Diagnostic Error Logs** (`DiagnosticLogsScreen` with automatic token/key redaction), and 100% free versioned `.rsbk` v4 snapshots (with ISBN-13 child ID remapping and interactive conflict diff review), full `.zip` media archives, and RFC-4180 CSV exports.

---

## Free vs. Pro

Essential reading, cataloging, and backup tools are free forever—optional aesthetic perks and encrypted cloud sync support independent development.

| Capability | Free Tier | Pro Tier |
| :--- | :---: | :---: |
| **Unlimited Books, Shelves, Series Tracker & Live Search** | ✅ Free | ✅ Included |
| **2.5D Spines, Spine Cropper, 3D Viewer & Back Covers** | ✅ Free | ✅ Included |
| **In-App EPUB & PDF Readers, Focus Timer & OCR Quotes** | ✅ Free | ✅ Included |
| **Audiobook `hh:mm` Tracking & Lending Return Reminders** | ✅ Free | ✅ Included |
| **Sub-Ratings, Habit Streaks, Backfill & Stats Charts** | ✅ Free | ✅ Included |
| **All 4 Wood Styles & 7 Light/Botanical Wall Themes** | ✅ Free | ✅ Included |
| **Dark Wall Themes (Dark Academia Study, Nordic Slate)** | — | ✅ Pro |
| **Built-In Shelf Props, Spacer Gap & Custom Prop Uploads** | ✅ Free | ✅ Included |
| **Vintage Desk Clock Prop** | — | ✅ Pro |
| **Shelf Lighting Overlays (Warm Sconce, Fairy Lights, Moonlight)** | — | ✅ Pro |
| **Focus Timer Soundscapes (`Gentle Rain` free; Hearth, Library, Forest Breeze)** | ✅ Rain Free | ✅ All Tracks |
| **Shareable Wrap-Up Cards (`Classic Cream` free; Midnight Academia, Gilded Library)** | ✅ Classic Free | ✅ All Themes |
| **`.rsbk` Snapshots, `.zip` Full Archives & CSV Import/Export** | ✅ 100% Free | ✅ Included |
| **Google Drive AppData Cloud & Incremental Media Sync** | — | ✅ Pro |

*Pro can be unlocked via a single fair store purchase or an offline cryptographically signed community/book-club voucher token.*

---

## Quickstart

### Prerequisites
* **Flutter SDK** compatible with **Dart `^3.5.4`** ([`pubspec.yaml`](pubspec.yaml))
* Platform toolchain for Android, iOS, macOS, or Windows desktop

### Run Locally
```bash
# 1. Install dependencies
flutter pub get

# 2. Verify formatting, Markdown links, static analysis, and offline tests
dart format --output=none --set-exit-if-changed lib test tool
dart run tool/check_markdown_links.dart
flutter analyze --fatal-infos --fatal-warnings lib/
flutter test --exclude-tags integration

# 3. Launch the app
flutter run
```

---

## Documentation & Roadmap

* [**README_DEV.md**](README_DEV.md) — Architecture diagrams, Drift Schema v9 specifications, OPDS sync, `.rsbk` conflict resolution, Ed25519 voucher tooling, accessibility audits, and CI workflows.
* [**ROADMAP.md**](ROADMAP.md) — Current feature inventory, release-readiness gaps, and prioritized future phases (for contributors and planning agents).
* [**requirement.md**](requirement.md) — Functional (`FR-*`), schema, and non-functional requirements specification.
* [**plan.md**](plan.md) — Completed engineering phase history and verification summary.
