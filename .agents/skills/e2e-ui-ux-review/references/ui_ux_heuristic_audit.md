# Comprehensive UI, UX, and Flow Heuristic Audit Guide

When auditing application screens and user flows from captured screenshots, systematically evaluate the visual design, user experience ergonomics, and cross-screen flows against these industry heuristics.

---

## 1. Visual Design & UI Polish

### A. Typography & Hierarchy
- [ ] **Type Scale Consistency**: Are headings, subheadings, body text, and captions adhering to a defined typographic scale (e.g., Major Second or Minor Third)?
- [ ] **Heading Legibility**: Do headers clearly contrast with backgrounds? Are font weights (Regular, Medium, Semi-Bold, Bold) used meaningfully to establish priority?
- [ ] **Line Length & Truncation**: Does long text truncate gracefully (with ellipses or expanding pills) without breaking component borders or overflowing?
- [ ] **Numbers and Metadata**: Are numerical values (counters, dates, ratings, prices) legible and distinct from descriptive labels?

### B. Color & Contrast (WCAG 2.1 AA)
- [ ] **Contrast Ratios**: 
  - Standard body text must maintain a minimum contrast ratio of **4.5:1** against the background.
  - Large text (18pt+ or 14pt bold+) must maintain at least **3:1**.
  - UI components and graphical objects (borders, icons) must meet **3:1**.
- [ ] **Dark / Light Theme Harmony**: In dark mode, are pure black (#000000) surfaces softened to dark grays (#121212 - #1E1E1E) to reduce eye strain and provide surface depth?
- [ ] **Semantic Color Discipline**: Are green, red, amber, and blue reserved strictly for success, destructive/error, warning, and informational states?

### C. Spacing, Rhythm & Layout Grid
- [ ] **8-Point Grid Alignment**: Are margins, paddings, and component heights divisible by 4 or 8 (8dp, 16dp, 24dp, 32dp)?
- [ ] **Clustering & Proximity**: Do related controls group closely together, with distinct breathing room separating independent sections?
- [ ] **Screen Safe Areas**: Does layout comfortably clear device notches, status bars, and home indicator gestures without awkward overlap?

---

## 2. User Experience (UX) & Usability

### A. Affordances and Tap Targets
- [ ] **Interactive Clarity**: Do buttons look like buttons? Are cards with click actions distinguished from static informational containers?
- [ ] **Minimum Touch Targets**: Every clickable element must meet the **48x48dp** (or 44x44pt on iOS) touch target requirement, even if the visible glyph is smaller.
- [ ] **Disabled vs. Active States**: Are inactive buttons clearly dimmed (e.g. 38% opacity) rather than confusingly identical to clickable controls?

### B. Empty, Error, and Loading States
- [ ] **Delightful Empty States**: If a list, shelf, or search is empty, does the screen provide:
  - An expressive illustration or icon
  - Friendly, reassuring explanatory text
  - A primary Call To Action (e.g., "+ Add Item" or "Browse Library")?
- [ ] **Graceful Error Recovery**: If data fails to load, is there a clear "Retry" button rather than a silent failure or cryptic exception code?
- [ ] **Skeleton Screens vs. Spinners**: For content-heavy screens, are skeleton shimmer loaders used to preserve spatial stability over jarring spinners?

### C. Cognitive Load & Information Architecture
- [ ] **Fitts' Law & Thumb Zone**: Are primary actions (e.g. FAB, Bottom Action Bar, Primary CTA) reachable comfortably within the natural thumb zone on mobile screens?
- [ ] **Progressive Disclosure**: Are dense settings or forms chunked into logical steps, accordions, or modal sheets rather than an overwhelming continuous wall of inputs?

---

## 3. User Flow & Navigation Efficiency

### A. Step Count & Friction Points
- [ ] **Primary Action Distance**: Can the user accomplish the core value proposition (e.g., adding an item, starting a timer, opening a reader) within 1-2 taps from the home screen?
- [ ] **Redundant Confirmations**: Are low-risk or easily reversible actions forced through unnecessary confirmation popups?
- [ ] **Form Optimization**: Are text inputs pre-focused, and are virtual keyboard types matched properly (e.g. number pad for pages/ratings)?

### B. Navigation & Mental Model
- [ ] **Predictable Back Navigation**: Does tapping Back consistently return the user to the expected previous context without resetting unsaved form state?
- [ ] **Modal Dismissal**: Can sheets and dialogs be dismissed intuitively by dragging down or tapping outside the scrim?
- [ ] **Clear Exit Paths**: Does every sub-flow have an obvious "Cancel" or "Done" button in the navigation header?

---

## 4. Prioritizing Findings

When scoring issues discovered during the audit, categorize them into three priority tiers:

- **P0 - Critical Blocker / Broken Experience**:
  - RenderFlex overflow (yellow/black striped error tape)
  - Missing glyphs / tofu boxes
  - Invisible text (white-on-white or dark-on-dark contrast failure)
  - Dead-end screen with no navigation back
  - Missing primary CTA on empty state

- **P1 - High-Impact UX Friction**:
  - Touch targets below 48x48dp causing mis-taps
  - Redundant navigation hurdles (requiring 4 taps for a 1-tap task)
  - Inconsistent button styles across screens
  - Confusing icon metaphors without tooltips or labels

- **P2 - Visual Polish & Delight**:
  - Inconsistent corner radii (mixing 8dp and 20dp cards arbitrarily)
  - Uneven padding (12dp on left, 16dp on right)
  - Missing subtle elevation or borders on dark backgrounds
  - Opportunities for micro-interactions or smooth Hero animations
