# ReadSanctuary (ShelfCraft)

> **A tactile, local-first 2.5D/3D visual bookshelf, built-in eBook (EPUB & PDF) reader, and personal reading companion—designed so your library belongs to you.**

[![Flutter](https://img.shields.io/badge/Framework-Flutter-02569B?logo=flutter)](https://flutter.dev)
[![Dart SDK](https://img.shields.io/badge/Dart-%5E3.5.4-0175C2?logo=dart)](pubspec.yaml)
[![Version](https://img.shields.io/badge/Version-1.2.0%2B3-teal)](pubspec.yaml)
[![Database](https://img.shields.io/badge/Storage-Local%20SQLite%20(Drift%20v6%20%2B%20FTS5)-success)](lib/data/local/database.dart)
[![Developer Guide](https://img.shields.io/badge/Docs-Developer%20Manual-orange)](README_DEV.md)

*(Note: This repository began under the working name **ShelfCraft** and was rebranded across the app and package metadata to **ReadSanctuary**; you will see both names in older design docs and legacy preference keys.)*

---

## Table of Contents
- [What ReadSanctuary Is](#-what-readsanctuary-is)
- [Why This App Exists](#-why-this-app-exists)
- [Visual Overview](#-visual-overview)
- [Navigation & App Structure](#-navigation--app-structure)
- [Features & Why Each Feature Is There](#-features--why-each-feature-is-there)
  - [1. Tactile 2.5D Bookshelf & Shelf Styling](#1-tactile-25d-bookshelf--shelf-styling)
  - [2. Interactive 3D Book Viewer](#2-interactive-3d-book-viewer)
  - [3. Library Grid/List View, Multi-Shelf Organization & FTS5 Search](#3-library-gridlist-view-multi-shelf-organization--fts5-search)
  - [4. Book Intake, Barcode Scanning, Dual-API Lookup & Free Public-Domain Catalogs](#4-book-intake-barcode-scanning-dual-api-lookup--free-public-domain-catalogs)
  - [5. Built-In Reflowable EPUB & PDF Readers](#5-built-in-reflowable-epub--pdf-readers)
  - [6. Focus Reading Timer, OCR Quote Scanner, Sub-Ratings & Habit Analytics](#6-focus-reading-timer-ocr-quote-scanner-sub-ratings--habit-analytics)
  - [7. Home Screen App Widget & Social Sharing](#7-home-screen-app-widget--social-sharing)
  - [8. Zero-Lock-In Backups, CSV Migration & Cloud Sync](#8-zero-lock-in-backups-csv-migration--cloud-sync)
  - [9. Free vs. Pro & Offline Gift Codes](#9-free-vs-pro--offline-gift-codes)
- [Technical Architecture at a Glance](#-technical-architecture-at-a-glance)
- [Running & Building Locally](#-running--building-locally)

---

## 📖 What ReadSanctuary Is

**ReadSanctuary** is an **offline-first, local-first Flutter book tracker, visual library organizer, and eBook/PDF reader** stored entirely in an on-device SQLite database (Drift Schema v6 with SQLite FTS5 full-text search).

Instead of forcing you to choose between a sterile spreadsheet tracker, a social-media reading feed, a separate eBook reader, and a photo-only bookshelf app, ReadSanctuary brings the full reading workflow into one private, ad-free place:

1. **Curate visually:** Display your books on customizable 2.5D wooden shelves (with procedurally scaled spines, custom spine/sprayed-edge crops, face-out covers, and decorative props) or switch in one tap to a high-density Library Grid / List view.
2. **Inspect physically:** Open any volume in an interactive 6-face 3D book viewer complete with dynamic thickness, paper-edge striations, custom or generated back covers, and a silk progress ribbon.
3. **Catalog rapidly:** Add books via single or continuous batch ISBN barcode scanning, dual-API online lookup (Google Books + OpenLibrary), Goodreads/StoryGraph CSV import, manual entry, or free public-domain downloads from Standard Ebooks, Project Gutenberg, and the Internet Archive.
4. **Read & reflect in-app:** Read `.epub` and `.pdf` files right inside the app, time physical reading sessions with an OS-kill-resilient stopwatch, scan quotes from printed pages using on-device OCR, score books across 0.25-star sub-ratings, and track streaks and yearly reading goals.
5. **Own your data forever:** Export and restore your entire library anytime via portable versioned `.rsbk` snapshots (with Last-Write-Wins smart merge), byte-for-byte `.zip` archives (database + media), or RFC-4180 CSVs—completely free.

---

## 💡 Why This App Exists

Most reading apps break down around one of four frustrations:

| Problem with Conventional Book Apps | How ReadSanctuary Solves It |
| :--- | :--- |
| **Spreadsheet fatigue vs. manual photography:** Text lists feel lifeless, while visual shelf apps often force you to photograph and crop every spine before your shelf looks good. | **Procedural 2.5D spines out of the box** derive thickness from page count, height from format, and color + contrast text from cover art—while still letting you upload real spine/edge photos for special editions. |
| **Fragmented reading tools:** Readers often scan books in one app, read EPUBs/PDFs in another, keep quotes in a notes app, and track habits in a fourth. | **Unified local workspace:** In-app EPUB/PDF readers, focus timer, OCR quote scanner, ratings, and stats all write to the same SQLite database automatically. |
| **Broken series & rigid shelves:** Half-numbered novellas (`#0.5`, `#2.5`) break integer series sorting, and single-shelf buckets force awkward choices. | **Decimal `REAL` series indices** keep novellas in canonical reading order, and a **many-to-many `book_shelves` model** lets books belong to multiple collections simultaneously. |
| **Cloud lock-in & paywalled exports:** Proprietary servers shut down, sell reading habits, or lock backups behind subscriptions. | **100% local SQLite + free open exports** (`.rsbk`, `.zip`, CSV) guarantee your library stays portable and readable without an account or internet connection. |

---

## 📸 Visual Overview

| 2.5D Wooden Bookshelf & Props | Library Grid & Live Filter | Interactive 3D Book Viewer |
| :---: | :---: | :---: |
| ![Populated 2.5D Shelves](screenshots/01_bookshelf_3d/02_populated_shelves.png) | ![Library Grid View](screenshots/02_library_grid_and_filter/01_library_grid_view.png) | ![3D Book Viewer](screenshots/04_3d_book_viewer/01_3d_front_angle.png) |

| Book Detail & Sub-Ratings | In-App EPUB Reader | Active Focus Timer |
| :---: | :---: | :---: |
| ![Book Detail Overview](screenshots/03_book_detail/01_book_detail_overview.png) | ![EPUB Reader Screen](screenshots/12_reader/01_epub_reader_screen.png) | ![Focus Reading Timer](screenshots/08_reading_timer/01_reading_timer_active.png) |

| Stats & Streak Analytics | Search & Free Classics | Settings & Free Backups |
| :---: | :---: | :---: |
| ![Reading Stats Overview](screenshots/09_stats_screen/01_stats_overview.png) | ![Book Search Results](screenshots/05_search_and_free_books/02_search_results.png) | ![Settings and Backup](screenshots/10_settings_and_backup/01_settings_backup_overview.png) |

---

## 🧭 Navigation & App Structure

ReadSanctuary uses a three-destination bottom navigation bar defined in [`ReadSanctuaryApp`](lib/app.dart):

1. **Bookshelf (`BookshelfScreen`)** — Your primary home view, switching between **2.5D Wooden Shelves** and **Library Grid / List View**, with top-bar actions for **ISBN Barcode Scanner**, **Live Search**, **View Switcher**, **Horizontal Reorder Mode**, and an overflow menu for **Manage Shelves**, **Find Free Books**, **Add Shelf**, and **Share Shelf Image**, plus the **+ Add Book** floating button.
2. **Stats (`StatsScreen`)** — Habit streaks (`Current` and `Best`), editable **Yearly Reading Goal**, total books/pages/hours summary, **Pages Read (Last 6 Months)** bar chart, **Format Distribution** pie chart, and a quick button to **Log Past Session**.
3. **Backup & Pro (`SettingsBackupScreen`)** — Local database & cover cache size telemetry, **Manage Shelves & Categories**, 100% free `.rsbk` / `.zip` / CSV import & export, Home Screen Widget refresh, gift code redemption, and Pro Google Drive AppData sync.

---

## ✨ Features & Why Each Feature Is There

### 1. Tactile 2.5D Bookshelf & Shelf Styling

#### Procedural 2.5D Book Spines
* **What it does:** [`BookSpine25DWidget`](lib/presentation/screens/bookshelf/widgets/book_spine_25d_widget.dart) renders every book on a shelf as a shaded 2.5D spine without requiring manual photos:
  * **Page-proportional thickness:** Width scales smoothly from page count via `(pageCount.clamp(80, 1200) / 14.0).clamp(26.0, 62.0)` logical pixels—so an 800-page fantasy epic looks noticeably thicker than a 150-page novella.
  * **Format-aware heights:** Hardcovers stand at `185 dp`, Paperbacks at `170 dp`, Audiobooks at `165 dp`, and eBooks at `160 dp` ([`BookFormat`](lib/core/constants/book_formats.dart)).
  * **Color & contrast intelligence:** [`ColorExtractor`](lib/core/utils/color_extractor.dart) extracts the dominant/vibrant/muted color from downloaded covers using `palette_generator` (or generates a deterministic palette from the title when offline) and selects black or white spine lettering via luminance (`computeLuminance() > 0.5`).
  * **Visual texture & lighting:** Blends an ambient left-edge slice of the front cover (when present), top/bottom metallic gold foil bands, a left hinge crease groove, and a 5-stop horizontal cylindrical lighting gradient, wrapped in `RepaintBoundary` for smooth scrolling.
* **Why it is there:** Importing 200 books from Goodreads or scanning a shelf shouldn't give you 200 blank rectangles—or force you to photograph every book spine one by one. Procedural spines deliver an immediately believable shelf the second a book is added.

#### Custom Spine & Sprayed-Edge Cropper
* **What it does:** [`SpineCropperScreen`](lib/presentation/screens/spine_cropper/spine_cropper_screen.dart) lets you snap a photo with your camera, pick one from your gallery, or crop from the existing cover using `crop_your_image` locked to a tall `1 : 4.8` physical spine aspect ratio. Cropped textures are saved to `<AppDocs>/media/spines/{bookId}.jpg` and rendered directly beneath the 3D cylindrical lighting shader.
* **Why it is there:** Readers who own clothbound classics, stamped antiques, or special sprayed/stenciled-edge editions want their real edition artwork on the shelf rather than a generic solid spine.

#### Face-Out Covers vs. Spine View
* **What it does:** From any book's detail page, [`ShelfSettingsCard`](lib/presentation/screens/book_detail/widgets/shelf_settings_card.dart) toggles that book between **2.5D Spine View** and **Front Cover View** ([`BookCoverTiltWidget`](lib/presentation/screens/bookshelf/widgets/book_cover_tilt_widget.dart)), which displays the cover face-out with a subtle 3D perspective tilt and drop shadow (with an embossed leather procedural fallback if no cover image exists).
* **Why it is there:** Real book lovers turn favorite covers or active reads face-out on their shelves as focal points.

#### Wood Styles, Wall Backdrops & Decorative Props (Built-In + Free Custom Uploads)
* **What it does:** Each shelf can be styled independently ([`ShelfWoodTheme` & `ShelfWallTheme`](lib/core/theme/shelf_themes.dart), [`WoodenShelfRow`](lib/presentation/screens/bookshelf/widgets/wooden_shelf_row.dart), [`ShelfPropWidget`](lib/presentation/screens/bookshelf/widgets/shelf_prop_widget.dart), [`PropSelectionSheet`](lib/presentation/screens/bookshelf/dialogs/prop_selection_sheet.dart)):
  * **4 Wood Finishes (all free):** *Classic Oak*, *Dark Walnut*, *Rich Mahogany*, and *Light Birch*, painted with a perspective top plank, beveled front fascia, and wall drop shadow.
  * **9 Wall Backdrops (7 free, 2 Pro):** *Warm Cream Plaster*, *Clean Minimalist White*, *Soft Sage Plaster*, *Misty Studio Grey*, *Warm Terracotta Clay*, *Natural Cozy Linen*, and *Vintage Botanical Sage* free; *Dark Academia Study* and *Nordic Slate* in Pro.
  * **Built-In Props & Spacer Gaps:** 7 illustrated raster props (*Monstera Deliciosa*, *Succulent Plant*, *Amber Glow Candle*, *Artisan Coffee Mug*, *Vintage Brass Bookend*, *Sleeping Cat*, *Vintage Desk Clock*), 4 stylized vector props (*Vintage Reading Glasses*, *Antique Desktop Globe*, *Feather Quill & Inkwell*, *Amethyst Crystal Geode*), and a `28 dp` **Empty Spacer Gap**.
  * **Custom User Props (100% Free):** [`AddCustomPropDialog`](lib/presentation/screens/bookshelf/dialogs/add_custom_prop_dialog.dart) and [`CustomPropsNotifier`](lib/data/services/custom_props_service.dart) let you upload any photo or transparent PNG from camera or gallery, preview it resting on a shelf plank, pick Small (`55 dp`), Medium (`80 dp`), or Large (`110 dp`) height, and place it on any shelf. Props can also be moved between shelves or removed anytime.
* **Why it is there:** Bookshelves express personality—plants, mugs, figurines, and empty breathing space separate genres and make digital shelves feel warm and lived-in rather than mechanical. Keeping custom props free lets readers personalize their shelves with their own trinkets without paywalls.

#### Horizontal Drag-and-Drop Reordering
* **What it does:** Tapping the **Reorder (`⇄`)** icon in the bookshelf app bar puts every shelf row into horizontal `ReorderableListView` mode so you can drag books, props, and spacer gaps into any sequence, persisting positions atomically via [`ShelfDao.reorderShelfItems`](lib/data/local/daos/shelf_dao.dart).
* **Why it is there:** Readers organize shelves by vibe, color rainbow, height, series order, or priority—not just database insertion order.

---

### 2. Interactive 3D Book Viewer

* **What it does:** Long-pressing any book on a shelf—or tapping the cover badge in Book Detail—opens [`Interactive3dBookViewer`](lib/presentation/screens/bookshelf/widgets/interactive_3d_book_viewer.dart), a custom depth-sorted 6-face 3D book renderer featuring:
  * **Realistic proportions & hardcover overhang:** Width, height, and thickness scale from book format and page count, with `2.5 dp` board overhangs on hardcovers.
  * **All 6 faces rendered & lit:** Front cover, spine (custom crop or cover-tinted procedural), fore-edge and top/bottom paper blocks (with custom-painted page striations), and back cover (custom uploaded photo from **Set Back Cover**, or a procedural embossed back cover showing series badge, title, author, reading progress, star rating, and a simulated barcode with your book's real ISBN-13).
  * **Tactile silk reading ribbon:** When `lastReadPage > 1`, a crimson swallowtail ribbon hangs from the bottom page block at the exact depth proportional to your reading progress (`lastReadPage / pageCount`).
  * **Rich gestures & presets:** 360° touch drag with release inertia/momentum, pinch-to-zoom (`0.75×` to `2.3×`), double-tap reset, haptic detent clicks at cardinal angles, **Auto Orbit** turntable mode, and quick-jump angle chips (**3D View**, **Front Cover**, **Spine**, **Page Edges**, **Back Cover**), plus direct **Read** / **Upload PDF** and **Details** buttons.
* **Why it is there:** Digital trackers strip away the tactile joy of holding a physical book. The 3D viewer lets you admire cover art, custom back covers, edition thickness, and your bookmark ribbon position—and jump straight into reading.

---

### 3. Library Grid/List View, Multi-Shelf Organization & FTS5 Search

#### Instant Toggle: 2.5D Shelves ↔ Cover Grid / List View
* **What it does:** Tap the grid icon in the [`BookshelfScreen`](lib/presentation/screens/bookshelf/bookshelf_screen.dart) app bar to switch to [`LibraryGridView`](lib/presentation/screens/bookshelf/widgets/library_grid_view.dart), offering both a **3-column Cover Grid** (with completion checkmarks and progress bars) and a **List View** (with percentage progress bars), plus horizontal shelf filter chips (`All Books` + every custom shelf). Books without cover images render typographic [`CoverImageCard`](lib/presentation/widgets/cover_image_card.dart) cards tinted to their spine palette. View and sort preferences persist across restarts.
* **Why it is there:** A 2.5D wooden bookshelf is unbeatable for cozy browsing and aesthetic display, whereas a 500–2,000+ book catalog needs dense visual thumbnails, scannable completion percentages, and instant filtering.

#### Live SQLite FTS5 Full-Text Search
* **What it does:** Typing in the top search bar runs [`BookDao.watchSearchBooksFts`](lib/data/local/daos/book_dao.dart) against the `books_fts` SQLite FTS5 virtual table (`porter unicode61` tokenizer, BM25 ranking, query sanitization, and automatic `INSERT`/`UPDATE`/`DELETE` triggers). It indexes **title**, **authors**, **description/synopsis**, and **all saved notes & quotes** (`book_notes`).
* **Why it is there:** Simple `LIKE '%query%'` searches slow down on large libraries, miss word stems, and can't find a book when you only remember a character name from its blurb or a quote you saved months ago.

#### Multi-Attribute Filter & Sort Sheet
* **What it does:** [`LibraryFilterBottomSheet`](lib/presentation/screens/bookshelf/dialogs/library_filter_bottom_sheet.dart) + [`filteredBooksProvider`](lib/presentation/providers/filtered_library_provider.dart) lets you filter by **Reading Status** (*All*, *Reading*, *Finished*, *TBR*, *DNF*) and **Minimum Star Rating** (*Any*, *3.0+*, *4.0+*, *4.5+*), and sort ascending or descending by **Last Read**, **Title**, **Author**, **Progress %**, **Date Added**, or **Rating**.
* **Why it is there:** Helps large-library readers quickly answer practical questions like *"Which TBR books did I add most recently?"* or *"Show my highest-rated finished reads."*

#### Multi-Shelf Categorization & Manage Shelves Hub
* **What it does:** [`ManageShelvesScreen`](lib/presentation/screens/bookshelf/manage_shelves_screen.dart) provides drag-and-drop vertical shelf reordering, shelf creation, renaming, and deletion (which never deletes your books). Under the hood, Schema v6 adds the `book_shelves` junction table ([`BookShelves`](lib/data/local/tables/book_shelves.dart)) alongside `shelf_items` and `deleted_at` soft-delete timestamps.
* **Why it is there:** Readers organize along overlapping axes—status (*Currently Reading*), genre (*Cozy Sci-Fi*), and personal collections (*Signed Editions*, *2026 Challenge*)—and need to reorganize shelves safely without losing book data.

---

### 4. Book Intake, Barcode Scanning, Dual-API Lookup & Free Public-Domain Catalogs

#### Single & Rapid Batch ISBN Barcode Scanner
* **What it does:** [`BarcodeScannerScreen`](lib/presentation/screens/scanner/barcode_scanner_screen.dart) uses `mobile_scanner` with a targeted EAN-13 / EAN-8 viewfinder, torch toggle, camera switcher, and two modes:
  * **Single Mode:** Scans an ISBN, looks up metadata, shows a confirmation dialog with title/authors/ISBN, and adds it to your chosen shelf.
  * **Rapid Batch Mode:** Stays live on the camera feed, deduplicates already-scanned ISBNs, triggers haptic feedback, increments an on-screen counter, and asynchronously looks up and inserts each book onto your target shelf in the background.
* **Why it is there:** Manually typing titles or ISBNs for dozens of physical books is the #1 reason people abandon cataloging their home library. Batch mode lets you scan an entire shelf in one uninterrupted pass.

#### Dual-API Metadata Lookup & Pluggable Aggregator
* **What it does:** [`BookLookupService`](lib/data/remote/book_lookup_service.dart) and [`MetadataAggregatorService`](lib/data/remote/metadata_aggregator_service.dart) combine [`GoogleBooksApi`](lib/data/remote/google_books_api.dart) and [`OpenLibraryApi`](lib/data/remote/open_library_api.dart) with automatic fallback on errors, timeouts, or HTTP `429` rate limits, plus secondary field enrichment (filling missing covers, page counts, authors, descriptions, publishers, or publication years).
* **Why it is there:** Every public book API has blind spots—one might have the page count and blurb while the other has the cover art or obscure ISBN edition. Merging them automatically avoids half-empty book entries.

#### Free Public-Domain eBook Discovery & Smart Download Optimization
* **What it does:** [`BookSearchScreen`](lib/presentation/screens/book_search/book_search_screen.dart) and [`FreeBookService`](lib/data/remote/free_book_service.dart) search across **Standard Ebooks** (Atom catalog + New Releases), **Project Gutenberg** (via Gutendex), **OpenLibrary / Internet Archive** public scans, and **Google Books** in parallel—with a **Free to Read (PDF/eBook)** filter chip, plus a **Find Free PDF** shortcut directly on any book's detail page.
  * When downloading from Internet Archive, `FreeBookService` probes for a lightweight (~1–2 MB) reflowable OCR `.epub` before downloading a huge 30–120 MB scanned PDF.
  * [`ImageStorageHelper`](lib/core/utils/image_storage_helper.dart) inspects ZIP magic bytes (`PK\x03\x04`) on downloaded files so EPUBs mislabeled as `.pdf` are automatically saved as `.epub` and opened in the reflowable reader.
* **Why it is there:** Classic literature should be accessible cleanly and instantly without hunting third-party websites or burning mobile data on massive image-scanned PDFs when crisp, lightweight EPUBs exist.

#### Manual Entry, Multi-Format Support, Fractional Series & Book Lending
* **What it does:** [`AddBookDialog`](lib/presentation/screens/bookshelf/dialogs/add_book_dialog.dart) and [`EditBookDialog`](lib/presentation/screens/book_detail/dialogs/edit_book_dialog.dart) let you create or override any field—supporting **Paperback**, **Hardcover**, **eBook**, and **Audiobook**, statuses **Want to Read (TBR)**, **Currently Reading**, **Finished**, **Did Not Finish (DNF)**, and **Lent Out** (with a dedicated **Lent to (Borrower Name / Date)** field displayed as a badge on [`BookDetailHeader`](lib/presentation/screens/book_detail/widgets/book_detail_header.dart)), plus attaching local `.pdf` or `.epub` files via native file picker.
* **Fractional Series Support:** Series volume numbers are stored as SQLite `REAL` (`double`), so prequels and companion novellas like `#0.5`, `#1.5`, or `#2.5` sort accurately between main entries in [`BookDao.watchBooksBySeries`](lib/data/local/daos/book_dao.dart).
* **Why it is there:** Indie books, zines, ARCs, loaned copies, and multi-book sagas full of novellas don't fit rigid ISBN-only or integer-only rules.

---

### 5. Built-In Reflowable EPUB & PDF Readers

#### Pure-Dart Reflowable EPUB Reader
* **What it does:** [`EpubService`](lib/data/services/epub_service.dart) unpacks `.epub` archives natively in pure Dart (`archive` + `xml`—parsing `META-INF/container.xml`, OPF manifest, spine reading order, cover art, and sanitized XHTML chapters), and [`EpubReaderScreen`](lib/presentation/screens/epub_reader/epub_reader_screen.dart) displays them with:
  * **Virtualized paragraph rendering (`ListView.builder`)** per chapter for fast scrolling on large books.
  * **3 Reading Themes:** *Light*, *Sepia* (`#F8F1E3`), and OLED-friendly *Night* (`#18181B`).
  * **Typography controls:** `13 pt`–`26 pt` font size slider and *Serif* (`Georgia`), *Sans*, or *Monospace* (`Courier`) families, persisted in `SharedPreferences`.
  * **Chapter Table of Contents & Bookmarks:** Jump via TOC (showing chapter word counts) or save custom-labeled chapter bookmarks to `book_notes`.
  * **Automatic progress & session logging:** Auto-promotes `TBR` books to `Reading`, saves last read chapter, marks `Finished` with a `finishedAt` timestamp on reaching the final chapter, and logs a `ReadingSession` if read for ≥ 5 seconds.
* **Why it is there:** Using pure Dart (`archive` + `xml`) avoids dependency version conflicts with modern image packages (`crop_your_image`) and keeps your reading progress, bookmarks, and session time seamlessly synchronized without switching to an external eReader app.

#### Integrated PDF Reader
* **What it does:** [`PdfReaderScreen`](lib/presentation/screens/pdf_reader/pdf_reader_screen.dart) (powered by `flutter_pdfview`) provides vertical scroll or horizontal page-flip modes, Night Mode, a page-scrubber slider, **Jump to Page** dialog, named page bookmarks (`book_notes`), automatic `lastReadPage` / `finishedAt` updates, automatic reading session logging, and automatic handoff to `EpubReaderScreen` if a file's magic bytes indicate it is actually an EPUB.
* **Why it is there:** Technical manuals, research papers, graphic layouts, and public-domain scans often arrive as PDFs; reading them in-app keeps your progress and reading streaks accurate automatically.

---

### 6. Focus Reading Timer, OCR Quote Scanner, Sub-Ratings & Habit Analytics

#### Background-Kill-Resilient Focus Reading Timer
* **What it does:** [`ReadingTimerScreen`](lib/presentation/screens/timer/reading_timer_screen.dart) runs a distraction-free stopwatch styled to the book's spine color while continuously persisting `book_id`, `is_running`, `start_ms`, `last_tick_ms`, `accumulated_seconds`, and `start_page` to `SharedPreferences`. When you reopen the app after an OS background kill or reboot, elapsed time is recalculated from `last_tick_ms`. On completion, you enter your ending page, and it calculates pages read and reading pace (`pages/min`), logs the `ReadingSession`, and promotes `TBR` → `Reading` or `Finished` (recording `finishedAt`).
* **Why it is there:** Physical and audiobook readers want to time sessions without keeping the screen awake or losing a 45-minute session because Android/iOS reclaimed memory in the background.

#### On-Device OCR Quote Scanner & Categorized Notes
* **What it does:** [`OcrQuoteScanner`](lib/presentation/screens/book_detail/ocr_quote_scanner.dart) uses on-device `google_mlkit_text_recognition` on camera or gallery photos of printed pages to populate an editable text field—or lets you type notes directly—categorized as **Quote**, **Thought**, or **Character** with an optional page number, saved in `book_notes` and immediately indexed by FTS5 search.
* **Why it is there:** Typing passages word-for-word breaks reading immersion, and uploading page photos to cloud OCR services compromises privacy and fails offline.

#### Granular 0.25-Star Sub-Ratings & 1-Click Review Sharing
* **What it does:** [`EditBookDialog`](lib/presentation/screens/book_detail/dialogs/edit_book_dialog.dart) supports `0.25`-step sliders (`0.00` to `5.00`) for overall rating plus four dimensions—**Plot**, **Characters**, **Writing**, and **Pacing**—along with a one-tap **Auto-Average to Overall** calculator (rounded to the nearest `0.25`) and color-coded badges on [`BookDetailHeader`](lib/presentation/screens/book_detail/widgets/book_detail_header.dart). From the app bar, **Share Review** formats your title, authors, overall rating, sub-ratings, series info, top 3 quotes, and top 3 thoughts via `share_plus`.
* **Why it is there:** Five whole stars lump wildly different reading experiences together. Quarter-star sub-ratings capture *why* a book worked (e.g., `4.75` Writing, `3.25` Pacing) and make sharing thoughtful reviews effortless.

#### Habit Streak Engine, Manual Backfill & Visual Stats
* **What it does:** [`StreakCalculator`](lib/core/utils/streak_calculator.dart) and [`StatsScreen`](lib/presentation/screens/stats/stats_screen.dart) display:
  * **Current & Best Daily Streak** ([`StreakCardsRow`](lib/presentation/screens/stats/widgets/streak_cards_row.dart)) with a **"Today Pending"** grace state if you read yesterday and haven't logged today yet.
  * **Manual Missed-Day Backfill** ([`LogManualSessionDialog`](lib/presentation/screens/timer/dialogs/log_manual_session_dialog.dart)) from either Stats or Book Detail to log past dates, pages, and minutes—automatically recalculating streaks.
  * **Editable Yearly Reading Goal** ([`YearlyGoalCard`](lib/presentation/screens/stats/widgets/yearly_goal_card.dart)) tracking finished books in the current calendar year by `finishedAt`.
  * **Reading Metrics & `fl_chart` Visualizations:** Total Books, Pages Read, Hours Spent, a 6-month **Pages Read** bar chart ([`MonthlyPagesBarChart`](lib/presentation/screens/stats/widgets/monthly_pages_bar_chart.dart)), and a **Format Distribution** pie chart ([`FormatDistributionPieChart`](lib/presentation/screens/stats/widgets/format_distribution_pie_chart.dart)).
* **Why it is there:** Strict streak counters punish real life—like reading a paperback on a flight or forgetting to log before midnight. Grace periods and retroactive backfilling measure your real reading consistency, not app check-in anxiety.

---

### 7. Home Screen App Widget & Social Sharing

* **Android / iOS Home Screen Shelf Widget:** From any shelf's `⋮` menu, choose **Pin to Home Widget** (or refresh anytime in Settings). [`ShelfWidgetService`](lib/data/services/shelf_widget_service.dart) renders [`ShelfHomeWidgetView`](lib/presentation/widgets/home_widget/shelf_home_widget_view.dart) offscreen at `400×200` (`2.5×` pixel ratio)—showing that shelf's real wood plank, wall theme, book spines/covers, and props—and syncs it to [`ReadSanctuaryWidgetProvider`](android/app/src/main/kotlin/com/readsanctuary/readsanctuary/ReadSanctuaryWidgetProvider.kt) via `home_widget`.
  * *Why it's there:* Brings your curated bookshelf directly onto your launcher home screen as a daily visual reminder of what you're reading.
* **1-Click Social Shelf Exporter:** [`ShelfShareExporter`](lib/presentation/screens/bookshelf/shelf_share_exporter.dart) captures the 2.5D bookshelf `RepaintBoundary` at `3.0×` pixel ratio into a crisp PNG and launches the OS share sheet.
  * *Why it's there:* Makes sharing aesthetic monthly wrap-ups and shelf snapshots effortless without awkward phone screenshots or cropping out navigation bars.

---

### 8. Zero-Lock-In Backups, CSV Migration & Cloud Sync

* **Versioned `.rsbk` Portable Snapshots + Idempotent Smart Merge:** [`BackupSerializer`](lib/data/backup/backup_serializer.dart), [`BackupDeserializer`](lib/data/backup/backup_deserializer.dart), and [`RestoreBackupService`](lib/data/backup/restore_backup_service.dart) export the entire relational library (`books`, `shelves`, `shelf_items`, `book_shelves`, `reading_sessions`, `book_notes`) into a compact Gzipped JSON `.rsbk` snapshot (`schema_version: 1`). Importing supports **Smart Merge** using deterministic **Last-Write-Wins (LWW)** on `updatedAt` (matching books by UUID or ISBN-13) as well as **Overwrite** mode.
  * *Why it's there:* Restoring backups or syncing across devices should never duplicate your entire catalog if you import the same snapshot twice.
* **100% Free Full `.zip` Library Archives (with Zip-Slip Defense):** [`BackupArchiveService`](lib/data/services/backup_archive_service.dart) checkpoints the SQLite WAL (`PRAGMA wal_checkpoint(FULL);`) and bundles `app_database.sqlite`, `backup_manifest.json`, and the entire `<AppDocs>/media/` directory (covers, back covers, cropped spines, custom props, PDFs/EPUBs) into a standard `.zip`. Restores validate manifest compatibility and verify canonical entry paths with `p.isWithin(...)` to block Zip-Slip path traversal.
  * *Why it's there:** True data ownership means you can back up and restore your complete library—including every image and eBook file—byte-for-byte offline for free.
* **Clean-Room Goodreads, StoryGraph & RFC-4180 CSV Import/Export:** [`CsvImportService`](lib/data/services/csv_import_service.dart) auto-detects Goodreads exports (sanitizing Excel-escaped `="978..."` ISBNs, mapping exclusive shelves, and extracting fractional series like `(Mistborn, #0.5)` from titles), StoryGraph CSVs, and generic/ReadSanctuary CSVs. Exporting outputs full RFC-4180 CSVs including all four sub-ratings (`Rating Plot`, `Rating Characters`, `Rating Writing`, `Rating Pacing`) for lossless round-tripping.
  * *Why it's there:** Migrating from legacy trackers—or leaving later if you ever choose to—must take one tap, not hours of spreadsheet cleanup.
* **Local Storage & Cache Manager:** [`SettingsBackupScreen`](lib/presentation/screens/settings_backup/settings_backup_screen.dart) + [`CoverCacheManager`](lib/core/utils/cover_cache_manager.dart) report exact SQLite DB size and cached cover size with one-tap cache clearing.
  * *Why it's there:** Offline cover caching speeds up rendering and works in Airplane Mode while letting you see and reclaim disk space whenever you want.
* **Automated Google Drive AppData Sync (Pro):** [`GoogleDriveBackupService`](lib/data/services/google_drive_backup_service.dart) authenticates using strictly `DriveApi.driveAppdataScope`—a sandboxed app-only space that cannot read or touch your personal Drive files—and uploads `.rsbk` snapshots with automatic **5-snapshot rolling retention**.
  * *Why it's there:** Gives supporters effortless multi-device cloud redundancy without compromising Google Drive privacy.

---

### 9. Free vs. Pro & Offline Gift Codes

ReadSanctuary follows an ethical **zero-hostile-lock-in** model enforced in [`ProFeatureGate`](lib/data/services/revenuecat_service.dart):

| Capability | Free Tier | Pro Tier |
| :--- | :---: | :---: |
| **Unlimited Books, Multi-Shelf Links & FTS5 Search** | ✅ Free | ✅ Included |
| **2.5D Spines, Spine Cropper, 3D Viewer & Back Covers** | ✅ Free | ✅ Included |
| **In-App EPUB & PDF Readers, Focus Timer & OCR Quotes** | ✅ Free | ✅ Included |
| **Sub-Ratings, Habit Streaks, Backfill & Stats Charts** | ✅ Free | ✅ Included |
| **All 4 Wood Styles (`oak`, `walnut`, `mahogany`, `birch`)** | ✅ Free | ✅ Included |
| **7 Light/Botanical Wall Themes** | ✅ Free | ✅ Included |
| **Dark Wall Themes (`Dark Academia Study`, `Nordic Slate`)** | — | ✅ Pro |
| **11 Built-In Shelf Props + Spacer Gap** | ✅ Free | ✅ Included |
| **Vintage Desk Clock Prop (`clock_vintage`)** | — | ✅ Pro |
| **Custom User-Uploaded Shelf Props** | ✅ 100% Free | ✅ Included |
| **`.rsbk` Snapshots, `.zip` Full Archives & CSV Import/Export** | ✅ 100% Free | ✅ Included |
| **Google Drive AppData Sync (5-Snapshot Retention)** | — | ✅ Pro |

* **Offline Gift & Community Codes:** [`ProUserNotifier`](lib/data/services/revenuecat_service.dart) and [`GiftRedeemDialog`](lib/presentation/screens/settings_backup/dialogs/gift_redeem_dialog.dart) support RevenueCat purchases alongside offline gift/promo redemption (e.g., `GIFT-READSANCTUARY`, `BOOKWORM-PRO`, `READMORE-2026`, `SLOWREAD-VIP`, or generated `GIFT-*` / `PRO-*` / `VIP-*` codes ≥ 8 chars) persisted locally in `SharedPreferences`. Tapping the `ReadSanctuary v1.2.0` footer 7 times in Settings also opens the voucher/debug menu.
* **Why it is there:** Essential reading, cataloging, and backup rights should never be paywalled—while optional cosmetics and cloud sync keep development sustainable, and gift codes let book clubs, friends, and testers unlock Pro offline.

---

## 🏗️ Technical Architecture at a Glance

ReadSanctuary uses a clean, offline-first layered architecture:

* **`lib/domain/`** — Pure Dart entities (`BookEntity`, `ShelfEntity`, `ShelfItemEntity`, `ReadingSessionEntity`, `BookNoteEntity`, `BookMetadata`) and abstract repository/source contracts (`BookRepository`, `ShelfRepository`, `ReadingSessionRepository`, `BookMetadataSource`) with zero Flutter or Drift imports.
* **`lib/data/`** — Drift SQLite database ([`AppDatabase`](lib/data/local/database.dart) Schema v6, `Books`, `Shelves`, `ShelfItems`, `BookShelves`, `ReadingSessions`, `BookNotes`, plus `books_fts` FTS5 triggers and indices), DAOs (`BookDao`, `ShelfDao`, `SessionDao`), `.rsbk` & `.zip` backup engines, pure-Dart `EpubService`, CSV importer/exporter, RevenueCat + gift entitlement service, and Dio REST clients (`GoogleBooksApi`, `OpenLibraryApi`, `FreeBookService`).
* **`lib/core/`** — Shared constants, Material 3 theme & shelf themes, `ColorExtractor`, `CoverCacheManager`, `ImageStorageHelper` (strictly storing relative paths under `<AppDocs>/media/` so backups stay portable across OSes), `Formatters`, and deterministic `StreakCalculator`.
* **`lib/presentation/`** — Riverpod providers (`filteredBooksProvider`, `libraryFilterProvider`, repository/source providers) and all screens/widgets (`bookshelf/`, `book_detail/`, `book_search/`, `epub_reader/`, `pdf_reader/`, `scanner/`, `spine_cropper/`, `timer/`, `stats/`, `settings_backup/`).
* **`test/`** — 29 unit, DAO, domain-purity, backup/archive, service, widget, and screenshot test suites.

For database schemas, shader formulas, and contributor guidelines, see [**README_DEV.md**](README_DEV.md).

---

## 💻 Running & Building Locally

### Prerequisites
* **Flutter SDK** compatible with **Dart `^3.5.4`** ([`pubspec.yaml`](pubspec.yaml))
* Platform toolchain for your target: Android SDK (for Android / Home Widget), Xcode (iOS / macOS), or Visual Studio C++ workload (Windows)

### Quickstart
```bash
# 1. Install dependencies
flutter pub get

# 2. (If modifying Drift tables or Riverpod annotations) Run code generation
dart run build_runner build --delete-conflicting-outputs

# 3. Run static analysis and tests
flutter analyze lib/
flutter test

# 4. Run the app
flutter run
```
