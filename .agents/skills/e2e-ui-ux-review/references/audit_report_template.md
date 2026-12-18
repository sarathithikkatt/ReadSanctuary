# End-to-End Screen Audit & UI/UX Review Report Template

When completing Phase 6 of the `e2e-ui-ux-review` skill, write the audit findings as a markdown artifact in `<Artifact Directory Path>/e2e_ui_ux_audit_report.md` using this template structure.

---

```markdown
# End-to-End Screen Audit & UI/UX Review Report

**Date**: [Current ISO Date]  
**App / Target**: [Application Name & Platform]  
**Total Screens Audited**: [Count] screens  
**Total Screenshots Captured**: [Count] captures  
**Overall UX Health Score**: [e.g., A- / 88%]  

---

## Executive Summary

[2-3 paragraphs providing high-level appraisal of the visual polish, consistency, usability, and navigation flow of the application.]

### Health Metrics
- **Visual Polish & Consistency**: [High / Moderate / Needs Work]
- **Usability & Accessibility**: [WCAG AA Compliant / Minor Issues]
- **Flow Efficiency**: [Low Friction / Moderate Steps / High Friction]

---

## Screen-by-Screen Breakdown

### 01. [Screen Name] (`screenshots/01_[screen_folder]/`)
- **Key Screenshots**:
  - [Empty State](file:///[workspace_path]/screenshots/01_screen/01_empty.png)
  - [Populated State](file:///[workspace_path]/screenshots/01_screen/02_populated.png)
- **Strengths**:
  - [Highlight visual elements done well]
- **Identified UI/UX Opportunities**:
  - **Issue**: [Description of layout, contrast, or hierarchy flaw]
  - **Heuristic**: [e.g., WCAG Contrast / Fitts' Law / Visual Hierarchy]
  - **Recommendation**: [Exact change or code suggestion]

---

### 02. [Screen Name] (`screenshots/02_[screen_folder]/`)
... [Repeat for each screen folder] ...

---

## Cross-Screen User Journey & Flow Analysis

### Flow 1: [e.g., Search -> Discovery -> Add Item Flow]
- **Steps Required**: [e.g., 4 steps]
- **Friction Points**: [Describe any redundant dialogs or unnecessary transitions]
- **Proposed Streamlining**: [How to compress into 2 steps or provide immediate visual feedback]

### Flow 2: [e.g., Edit Item -> Change Cover -> Save]
- **Steps Required**: [...]
- **Friction Points**: [...]
- **Proposed Streamlining**: [...]

---

## Prioritized Action Plan

| Priority | Screen / Flow | Issue Description | Suggested Fix | Impact |
|:---|:---|:---|:---|:---|
| **P0 (Critical)** | [Screen] | [e.g., Render overflow or missing back button] | [Concrete fix] | High |
| **P1 (High)** | [Screen] | [e.g., Touch target < 48dp or confusing icon] | [Concrete fix] | Medium-High |
| **P2 (Polish)** | [Screen] | [e.g., Inconsistent corner radius or spacing] | [Concrete fix] | Medium |

---

## Implementation Code Snippets

```dart
// [Optional: Specific Flutter / CSS / React code snippets implementing the top P0/P1 fixes]
```
```
