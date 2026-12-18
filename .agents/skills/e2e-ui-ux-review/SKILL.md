---
name: e2e-ui-ux-review
description: >-
  Trigger immediately whenever the user mentions "E2E screen testing", "E2E screen test", or asks for full end-to-end testing with screenshots, organizing screenshots into per-screen folders, and reviewing UI/UX and page navigation flows.
---

# End-to-End Testing, Screenshot Capture & UI/UX Flow Review

This skill guides the agent through running a comprehensive end-to-end (E2E) visual test suite, capturing high-fidelity screenshots of every screen, dialog, sheet, and edge state in an application, organizing them neatly into per-screen directories, and conducting a deep multimodal UI, UX, and navigation flow review.

---

## Workflow Overview

Follow this 6-phase procedure:

```
[Phase 1: Screen Inventory & Route Mapping]
                    │
                    ▼
[Phase 2: Automated Screenshot Capture]
                    │
                    ▼
[Phase 3: Per-Screen Organization & Storage]
                    │
                    ▼
[Phase 4: Multimodal Image Inspection]
                    │
                    ▼
[Phase 5: UI/UX & Flow Heuristic Evaluation]
                    │
                    ▼
[Phase 6: Comprehensive Audit Report & Action Plan]
```

---

## Phase 1: Screen Inventory & Route Mapping

Before capturing screenshots, catalog all destinations and states in the application:

1. **Scan Routes and Screens**:
   - Inspect navigation routes, tab controllers, screen widgets, drawer items, and menu actions.
   - List all primary screens, sub-screens, modals, bottom sheets, alert dialogs, and overlays.
2. **Identify State Variants per Screen**:
   - **Initial / Empty State**: Fresh install, empty library, no search results.
   - **Populated / Realistic State**: Rich seed data, long titles, varied images, multi-line notes.
   - **Interactive / Active State**: Selection mode, reordering mode, drag-and-drop, expanded filters, date pickers.
   - **Feedback States**: Loading spinners, progress bars, validation errors, success banners, paywalls.
3. **Establish Screen Numbering Scheme**:
   - Assign a zero-padded folder name to each screen/flow to maintain chronological and hierarchical order:
     - `01_home_or_bookshelf/`
     - `02_library_and_filters/`
     - `03_item_detail/`
     - `04_viewer_or_player/`
     - `05_search_and_discovery/`
     - `06_creation_or_scanner/`
     - `07_management_or_collections/`
     - `08_timer_or_activity/`
     - `09_stats_and_analytics/`
     - `10_settings_and_backup/`

---

## Phase 2: Automated Screenshot Capture

Execute the screenshot capture harness appropriate for the project technology stack:

### A. Flutter Projects
For Flutter applications, prefer a headless, fast, deterministic widget test harness using `RepaintBoundary` and in-memory mock/fake services rather than a slow device emulator.

1. **Check for Existing E2E Harness**:
   - Look in `test/presentation/` or `integration_test/` for existing test suites (e.g., `full_e2e_screenshots_test.dart`).
   - If present, run it via:
     ```bash
     flutter test test/presentation/full_e2e_screenshots_test.dart
     ```
2. **If Creating or Updating a Flutter E2E Harness**:
   - Use `testWidgets` with a realistic device viewport (e.g. `const Size(430, 932)` for modern flagship phones).
   - Wrap the root app widget in a `RepaintBoundary` with a `GlobalKey`.
   - Seed in-memory SQLite / Drift / Hive databases with realistic, visually diverse test fixtures.
   - Load device fonts (`Roboto`, `MaterialIcons`) to prevent blank glyph boxes ("tofu").
   - Read the detailed guide: [references/flutter_screenshot_guide.md](./references/flutter_screenshot_guide.md).

### B. Web Applications
For Web applications, use the built-in browser subagent, Playwright, or Puppeteer:
- Emulate both desktop (1440x900) and mobile (390x844) viewports.
- Wait for network idle and fonts/images to fully load before snapping screenshots.
- Read the detailed guide: [references/web_screenshot_guide.md](./references/web_screenshot_guide.md).

---

## Phase 3: Per-Screen Organization & Storage

Organize all captured screenshots systematically:

1. **Directory Structure**:
   Screenshots must be saved into a dedicated `screenshots/` directory at the project root, organized into numbered folders per screen:
   ```text
   screenshots/
   ├── 01_bookshelf/
   │   ├── 01_empty_shelf.png
   │   ├── 02_populated_shelf.png
   │   └── 03_reorder_mode.png
   ├── 02_library_grid_and_filter/
   │   ├── 01_all_books_grid.png
   │   └── 02_filter_bottom_sheet.png
   ├── 03_book_detail/
   │   ├── 01_detail_overview.png
   │   └── 02_notes_and_quotes.png
   ...
   ```
2. **Session Artifact Mirroring**:
   - Simultaneously copy or save screenshots to the conversation's artifact directory:
     `<Artifact Directory Path>/screenshots/<screen_folder>/<screenshot_name>.png`
   - This ensures the agent and user can view, embed, and reference images directly within markdown artifacts and chat reports.

---

## Phase 4: Multimodal Image Inspection

> [!IMPORTANT]
> Never skip reading the images. An automated audit without visual inspection produces generic feedback.

1. Use the `read_file` tool on key screenshots across each folder to visually inspect the actual rendered output.
2. Verify visual rendering accuracy:
   - Are fonts and icons rendering cleanly, or are there placeholder boxes / missing glyphs?
   - Are images, covers, or avatars rendering or showing broken asset errors?
   - Is there any yellow/black caution tape from Flutter RenderFlex overflow errors?
   - Are touch targets or text cut off by screen notches, navigation bars, or system bars?

---

## Phase 5: Deep UI/UX & Flow Heuristic Evaluation

Review each screen and the connecting user journeys across three distinct dimensions:

### 1. Visual UI Polish
- **Hierarchy & Focal Point**: Does the primary action or core data element immediately draw the eye?
- **Typography Scale**: Is there consistent scale across titles, subtitles, body text, and captions? Are headers legible against backgrounds?
- **Spacing & Rhythm**: Does layout adhere to an 8-point/4-point spacing grid? Is there uneven padding or cramped button clusters?
- **Color & Contrast**: Do text and foreground elements meet WCAG AA contrast standards (minimum 4.5:1 for normal text)? Does dark mode maintain adequate contrast?
- **Visual Polish**: Do cards, chips, and elevated surfaces have cohesive corner radii, shadows, and borders?

### 2. User Experience (UX) & Usability
- **Affordance & Tap Targets**: Are interactive elements clearly identifiable as clickable? Are touch targets at least 48x48dp?
- **Empty States**: Do empty screens provide welcoming copy, helpful illustrations, and a direct Call To Action (e.g. "Add your first book")?
- **Feedback & Confirmation**: Are non-trivial actions (delete, export, clear) guarded by confirmation dialogs? Do long tasks show progress?
- **Cognitive Load**: Is dense information broken into manageable tabs, collapsible sections, or progressive disclosure?

### 3. Navigation & Flow Efficiency
- **Click/Tap Distance**: How many taps does it take to perform primary actions (e.g. search -> add -> view)? Can any steps be combined?
- **Back Navigation & Breadcrumbs**: Can the user easily retreat from deep sheets or secondary views without losing state?
- **Dead Ends**: Does any screen leave the user stranded without navigation or next steps?
- **Discoverability**: Are power features (sorting, filtering, batch editing, statistics) easily discoverable or hidden under ambiguous icons?

For the full evaluation checklist, refer to [references/ui_ux_heuristic_audit.md](./references/ui_ux_heuristic_audit.md).

---

## Phase 6: Comprehensive Audit Report & Action Plan

Compile findings into a clean, structured Markdown Artifact titled `E2E Screen Audit & UI/UX Review`:

1. **Executive Summary**:
   - Total screens tested, total screenshots captured, overall visual and UX health rating.
2. **Screen-by-Screen Breakdown**:
   - Numbered list corresponding to each screen folder.
   - Clickable markdown links to local screenshot files (e.g. `[01_empty_shelf.png](file:///D:/Dev/ShelfCraft/screenshots/01_bookshelf/01_empty_shelf.png)`).
   - Summary of:
     - **Strengths**: What is working well visually and ergonomically.
     - **UI Issues**: Spacing, typography, contrast, alignment.
     - **UX Friction**: Confusing patterns, missing feedback, tap target sizing.
3. **Cross-Screen Flow Bottlenecks**:
   - Specific user journeys analyzed (e.g., Onboarding -> Search -> Add -> View -> Edit).
   - Friction points where steps can be streamlined or animated smoothly.
4. **Prioritized Action Plan**:
   - **P0 (Critical)**: Visual bugs, text overflows, missing icons, broken touch targets.
   - **P1 (High-Impact UX)**: Reducing unnecessary navigation steps, adding empty-state CTAs, enhancing contrast.
   - **P2 (Visual Delight & Polish)**: Micro-interactions, haptic feedback, subtle animations, typography refinements.
5. **Concrete Implementation Suggestions**:
   - Provide direct code snippets, layout changes, or style token adjustments to implement the recommendations.

Use the pre-formatted report structure in [references/audit_report_template.md](./references/audit_report_template.md).
