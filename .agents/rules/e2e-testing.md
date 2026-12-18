# E2E Screen Testing Trigger Rule

Whenever the user prompts with **"E2E screen testing"**, **"E2E screen test"**, or requests a full end-to-end screen capture and review:
1. Immediately activate and follow the `e2e-ui-ux-review` skill ([SKILL.md](../skills/e2e-ui-ux-review/SKILL.md)).
2. Execute the E2E test harness to capture screenshots of all screens and save them to per-screen folders under `screenshots/`.
3. Inspect the resulting screenshot images.
4. Deliver a comprehensive UI, UX, and navigation flow audit report with prioritized recommendations.
