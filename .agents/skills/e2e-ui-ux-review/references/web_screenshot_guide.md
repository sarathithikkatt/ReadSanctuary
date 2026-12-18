# Web End-to-End Screenshot Capture Guide

This guide details how to capture comprehensive full-page and component screenshots across web applications using Playwright, Puppeteer, or Antigravity's browser subagent.

---

## 1. Automated Capture with Playwright

Playwright is the industry standard for automated browser visual capture.

### Script Setup (`scripts/capture_screens.ts` or `.js`)

```typescript
import { chromium, devices } from 'playwright';
import * as path from 'path';
import * as fs from 'fs';

async function runScreenshotSuite() {
  const browser = await chromium.launch();
  
  // Set viewports: Desktop (1440x900) & Mobile (iPhone 14)
  const context = await browser.newContext({
    viewport: { width: 1440, height: 900 },
    deviceScaleFactor: 2,
  });

  const page = await context.newPage();
  const baseDir = path.resolve('screenshots');

  const capture = async (screenFolder: string, filename: string) => {
    const targetDir = path.join(baseDir, screenFolder);
    if (!fs.existsSync(targetDir)) fs.mkdirSync(targetDir, { recursive: true });
    
    // Ensure all network requests and animations settle
    await page.waitForLoadState('networkidle');
    await page.screenshot({
      path: path.join(targetDir, filename),
      fullPage: false,
    });
  };

  // 1. Landing / Dashboard
  await page.goto('http://localhost:3000/');
  await capture('01_dashboard', '01_overview.png');

  // 2. Open Filters Modal
  await page.click('button[aria-label="Filter"]');
  await page.waitForSelector('[role="dialog"]');
  await capture('02_filters', '01_filter_modal_open.png');

  // 3. User Settings
  await page.goto('http://localhost:3000/settings');
  await capture('03_settings', '01_general_settings.png');

  await browser.close();
}

runScreenshotSuite().catch(console.error);
```

---

## 2. Using Antigravity's Browser Subagent

For interactive web applications where no Playwright test script exists yet, delegate the capture task to the `browser` subagent:

1. **Invoke the Subagent**:
   ```json
   {
     "TypeName": "browser",
     "Role": "Web Visual Inspector",
     "Prompt": "Navigate to http://localhost:3000. For each main screen (Dashboard, Products, Cart, Checkout, Settings), take a screenshot and save it to screenshots/<number>_<screen_name>/<state>.png. Capture both empty and populated states."
   }
   ```
2. **Retrieve Captured Artifacts**:
   The browser subagent will save screenshots to the workspace/artifact directory and report back.

---

## 3. Best Practices for Web Visual Testing

1. **Disable CSS Animations / Carousels**:
   Inject CSS to disable transitions if animations cause blurry or mid-transition captures:
   ```css
   *, *::before, *::after {
     transition: none !important;
     animation: none !important;
   }
   ```
2. **Hide Ephemeral Elements**:
   Mask dynamic dates, rotating banners, or timestamps if doing visual regression diffing.
3. **Capture Focused Elements**:
   Capture dropdowns, tooltip states, and hover effects by triggering focus/hover before screenshotting.
