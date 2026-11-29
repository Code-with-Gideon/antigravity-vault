# Implementation Plan: Cue v2 Minimal Precision HUD & 24/7 Guided Screen Pilot

## Goal Description

This plan addresses three linked goals in two clean stages so we never duplicate bugs across projects:

1. **Stage 1 (Upgrade `C:\Users\HP\cue`):**
   - Fix **live quiz screen-change detection** so small text changes inside quiz cards trigger reliably within `~1.5s` instead of getting washed out by `8x8` coarse brightness hashing.
   - Fix **option/dropdown auto-close (focus theft)** so clicking Cue buttons or selecting quiz options never steals Windows OS focus (`WM_KILLFOCUS`) from your active quiz/browser window, and native Settings dropdowns never collapse under click-through hit-testing.
   - Redesign Cue into a **minimal, zero-emoji precision HUD** that replaces the borrowed purple-glass Cluely skin and 7 cramped action buttons with a slim `36px` floating bar, a single compact mode selector, and matte obsidian surfaces.
2. **Stage 2 (Replicate into a Shared Brain Pool + 24/7 Guided Assistant):**
   - Extract a shared **Synced Brain Hub (`brain-hub`)** so Cue, the new Guided Assistant, and every future app in your pool read and write one live memory timeline (synced cleanly with Antigravity CLI without risking SQLite corruption).
   - Scaffold the replicated sister app (proposed: `C:\Users\HP\pilot`) featuring a `$0/hr` idle local screen/app watcher, a full-screen click-through **Visual Spotlight Overlay** (live rings, step callouts, directional arrows), **Windows UI Automation + Set-of-Mark** element grounding, guarded **Mouse Assist** with an instant kill switch, and Google-Assistant-style voice/text activation.

---

## User Review Required (Brutal Advisor & Pre-Build Reality Checks)

> [!WARNING]
> **Reality Check 1 (24/7 API Cost & Rate-Limit Math):** Calling a cloud vision model continuously every 3 seconds for 12 hours/day equals `14,400` vision calls/day (`432,000`/month). On Gemini free tier you will hit `429 RESOURCE_EXHAUSTED` in under 20 minutes; on paid tier it burns real money watching idle windows.
> **Fix:** Run a **local $0/hr watcher** 24/7 (active window title + `160x90` pixel-diff ring buffer of the last 5 meaningful states, `< 1%` CPU). Fire the cloud Vision LLM **only** when you activate it (hotkey/voice) or step through an active Guided Task.

> [!CAUTION]
> **Reality Check 2 (Mouse Control Accuracy & Safety on Windows):** Raw LLM pixel guessing misses buttons ~30% of the time across Windows DPI scaling (`125%`/`150%`) and dual monitors. Worse, unguarded mouse automation can click destructive actions (Delete, Send, Purchase).
> **Fix:** Combine **Windows UI Automation (`UIAutomationClient`)** bounding boxes with numbered Set-of-Mark overlays so the model picks real OS controls (`"Click [4] Export"`), enforce **Confirm-Before-Click** by default, hard-block password/payment/admin prompts, and bind **instant abort** to `Esc` or moving your physical mouse `> 40px`. Note also that Windows UIPI blocks non-admin apps from clicking inside Elevated/Administrator windows (`Task Manager`, UAC, Admin PowerShell).

> [!IMPORTANT]
> **Reality Check 3 (Two-Way Sync with Antigravity CLI):** Antigravity CLI owns `C:\Users\HP\.gemini\antigravity-cli\conversation_summaries.db` (WAL SQLite with internal protobuf blobs). External apps writing directly into AGY's private SQLite DB risk corruption or schema breakage.
> **Fix:** Keep `conversation_summaries.db` **strictly read-only**. Create a shared Brain Hub folder (`C:\Users\HP\.agy-brain-hub\`) holding `sessions.jsonl` + distilled `shared-memory.md` that Cue, the Guide app, and future apps all read/write in real time, and sync a compact rolling summary into a markdown file loaded by AGY so every tool shares the same live memory safely.

> [!NOTE]
> **Reality Check 4 (Google-Assistant-Style Voice vs Client Calls):** An always-hot 24/7 microphone wake-word listener keeps Windows' mic icon lit constantly and can trigger Windows audio ducking during Zoom/Meet calls. We recommend **Global Push-to-Talk (`Alt+Space` / `Ctrl+Shift+Space`) + optional Hands-Free toggle** first, adding wake-word later only as an opt-in switch.

---

## System Architecture (Sayed Protocol + Diagram)

Think of the upgraded architecture like a newsroom with a shared whiteboard:
- **Stage 1 (Cue v2):** Gives Cue sharper glasses (`160x90` tiled pixel diff instead of blurry `8x8` brightness), quiet rubber-soled shoes (`WS_EX_NOACTIVATE` so clicking Cue never bumps your browser window out of focus), and a clean workbench with zero emojis.
- **Stage 2 (Brain Hub + Pilot App):** Puts a shared whiteboard (`~/.agy-brain-hub/`) on the wall. Antigravity CLI, Cue, Pilot, and every future app read from the whiteboard and pin new notes onto it in sync. Pilot adds a transparent projector over your monitor to circle exact buttons and optionally guide your mouse step by step.

```mermaid
flowchart LR
  AGY["Antigravity CLI DB (Read-Only)"] --> HUB["Shared Brain Hub (~/.agy-brain-hub)"]
  PLAY["Memory Playbooks & GEMINI.md"] --> HUB
  HUB <--> CUE["Cue v2 (Minimal Stealth HUD)"]
  HUB <--> PILOT["Pilot (24/7 Screen Guide + Mouse Assist)"]
  HUB <--> FUTURE["Future App Pool"]
  PILOT --> OVERLAY["Full-Screen Click-Through Spotlight Overlay"]
  PILOT --> UIA["Windows UI Automation + Guarded SendInput"]
```

---

## Stage 1: Cue v2 Design Brief (Senior Designer Phase 1 & 2)

### Phase 1: Problem & Art Direction
- **Context of use:** Desk power-user running dual `1920x1080` monitors across timed quizzes, live lectures, pair debugging, and client calls. The HUD must sit unobtrusively over bright web quizzes and dark IDEs without looking like a cluttered control panel.
- **Competitive benchmarks:**
  1. **Raycast:** Single command surface, crisp keyboard-first hierarchy, zero decorative bloat.
  2. **Linear:** Tinted obsidian surfaces, 1px hairline borders, quiet semantic status cues.
  3. **Arc Mini / Little Arc:** Compact floating utility chrome that stays out of the active viewport.
  4. **Braun / Teenage Engineering Field:** Instrument clarity, monochrome iconography, single purposeful warm accent.
- **Deliberate differentiation:** Replace Cluely's purple glassmorphism (`#2b013d` / `#3f3642`) and emoji tabs with a matte obsidian instrument bar (`#111315`) accented only by warm instrument amber (`#E5A93B`) on primary active triggers.

### Phase 2: Design Decisions & Tokens
1. **Typography:**
   - **Decision:** `'IBM Plex Sans', 'Segoe UI Variable Text', system-ui, sans-serif` (UI & answers) paired with `'IBM Plex Mono', 'Cascadia Code', ui-monospace, monospace` (shortcuts, code, counters).
   - **Rejected alternatives:** `Inter` / `Geist` (generic LLM default tell), system `Segoe UI` alone (flat hierarchy with weak numeric/shortcut clarity).
   - **Scale (max 3 sizes per view):** `14px` answer prose (`line-height: 1.52`, replacing oversized `20px` text), `12px` UI controls, `11px` mono shortcuts/metadata.
2. **Color Tokens (WCAG AA Verified):**
   - **Decision:** Matte tinted obsidian neutral ramp + single warm amber accent (`#E5A93B`, `9.6:1` dark-text contrast on primary buttons) + muted emerald `#34D399` strictly paired with text labels for live states.
   - **Rejected alternatives:** Existing Cluely purple (`#2b013d`) + Tailwind blue (`#3C83F5`); pure `#000000` with `#FFFFFF` text (harsh halation on dark displays).
3. **Layout & Decluttering (Hick's Law & Fitts's Law):**
   - **Toolbar (`36px` tall, down from 10 crowded items to 6 quiet controls):**
     `[ ::: ]  [ Mode: Quiz v ]  [ Run ]  [ Watch ]  [ Mic ]  |  [ Settings ] [ Hide ] [ x ]`
     - Drag grip uses 6 subtle dots without the word `"Drag"`.
     - Single **Mode Selector** (`Quiz`, `Debug`, `Class`, `Client`, `Say`, `Assist`, `Recap`) replaces the 7 wrapping buttons in `#action-row`, freeing ~80px of vertical space.
     - Opacity control lives cleanly inside Settings -> Display instead of cluttering the top bar.
     - Zero emojis anywhere across `index.html`, `renderer.js`, and `permissions.html` (all replaced by `14px-16px` stroke-1.75 Lucide SVGs).
4. **Motion:**
   - `160ms cubic-bezier(0.2, 0.8, 0.2, 1)` on panel expand/collapse and mode popover; zero looping animations except subtle live indicator pulse when actively listening/watching; respects `prefers-reduced-motion`.

```css
:root {
  --bg-bar: rgba(17, 19, 21, 0.94);
  --bg-panel: rgba(23, 26, 30, 0.96);
  --bg-elevated: #1E2228;
  --bg-hover: rgba(237, 241, 245, 0.07);
  --bd-hair: rgba(232, 236, 242, 0.09);
  --bd-strong: rgba(232, 236, 242, 0.17);

  --tx-1: #EDF1F5;
  --tx-2: #A3ADB8;
  --tx-mut: #6B7685;

  --accent: #E5A93B;
  --accent-ink: #111315;
  --accent-soft: rgba(229, 169, 59, 0.14);
  --live: #34D399;
  --danger: #F87171;

  --r-panel: 14px;
  --r-card: 10px;
  --r-ctrl: 8px;
  --r-pill: 999px;

  --font: 'IBM Plex Sans', 'Segoe UI Variable Text', system-ui, sans-serif;
  --mono: 'IBM Plex Mono', 'Cascadia Code', ui-monospace, monospace;
}
```

---

## Proposed Changes

### Component 1: Content-Aware Quiz Screen Watcher (Fixes Bug 1A)

#### [MODIFY] [screen.js](file:///C:/Users/HP/cue/src/screen.js)
- Add `captureWatcherFrame(opts = {})` capturing a `160x90` thumbnail (raw BGRA/RGBA buffer, ~`57 KB`) from the resolved target display, while keeping `captureHashFrame` (`32x32`) backwards-compatible for meeting slides (`src/slides.js`).

#### [MODIFY] [screen-watcher.js](file:///C:/Users/HP/cue/src/screen-watcher.js)
- Add pure, deterministic `computeRegionDiff(prevGray, nextGray, width, height, opts)`:
  - Converts frame to grayscale and divides the active content interior (masking bottom `6%` taskbar clock and top `5%` browser tab chrome) into an `8x6` grid of `48` spatial tiles.
  - Measures changed pixels (`|delta| >= 18`) per tile and overall changed-pixel ratio.
  - Emits change when `>= 2` tiles each shift by `>= 5%` of pixels (catches 1-2 lines of new quiz text immediately while ignoring a blinking cursor or mouse pointer in 1 tile) OR global pixel diff exceeds `1.5%`.
- Add sensitivity presets (`high` for quizzes/text, `medium` balanced, `low` for full slides) and an optional **fast-watcher tier** (`watcherUseFastModel: true` default for auto-watch so live quiz changes return in `~4-5s` instead of `25-35s`, while manual triggers respect your Smart toggle).
- Reduce debounce from `2` full poll intervals (`10s` at `5000ms` interval) to **1 quick settle re-check** (`~650ms` after change detected) so advancing to Question 2 triggers in under `2s` total.

---

### Component 2: Non-Focus-Stealing Overlay & Dropdown Lock (Fixes Bug 1B)

#### [MODIFY] [main.js](file:///C:/Users/HP/cue/main.js)
- Start Cue's overlay with `focusable: false` on Windows (`WS_EX_NOACTIVATE`) so clicking **Run / Mode / Watch / Hide / Drag** never sends `WM_KILLFOCUS` / `blur` to Chrome, Canvas, or any quiz dropdown!
- Add IPC handlers:
  - `window:set-focusable` (`(enabled) => { win.setFocusable(!!enabled); if (enabled) win.focus(); }`): renderer requests focus **only** when the user clicks into `#input` or opens Settings, and releases focusable back to `false` as soon as `#input` blurs, Enter sends, or Settings closes!
  - `screen:snapshot-now`: called synchronously on `pointerdown` on `#input` or action buttons **before** focus changes, caching a fresh screenshot inside `screenWatcher` so even if opening the text composer closes a browser dropdown, Cue analyzes the exact screenshot captured while the dropdown was open!

#### [MODIFY] [preload.js](file:///C:/Users/HP/cue/preload.js)
- Expose `setWindowFocusable: (v) => ipcRenderer.invoke('window:set-focusable', v)` and `snapshotScreenNow: () => ipcRenderer.invoke('screen:snapshot-now')`.

#### [MODIFY] [renderer.js](file:///C:/Users/HP/cue/renderer/renderer.js)
- Lock `setIgnore(false)` whenever `#settings-scrim`, `#onboard-scrim`, `#consent-scrim`, or the compact mode dropdown popover is open, preventing click-through `mousemove` from ever collapsing an open `<select>` or menu!
- Snapshot the screen on `pointerdown` over `#input` / mode triggers before elevating focusable state; drop focusable back to `false` on `blur` / `send()` / `closeSettings()`.
- Update `busyFailsafe` from `40000ms` -> `85000ms` to match `FIRST_TOKEN_TIMEOUT_SMART_MS` (`70000ms`).

---

### Component 3: Minimal Zero-Emoji Precision UI Redesign (Fixes Feedback #2)

#### [MODIFY] [icons.js](file:///C:/Users/HP/cue/renderer/icons.js)
- Add clean Lucide SVG paths needed to remove every emoji: `key`, `mic`, `sliders`, `sun-moon`, `shield`, `hand`, `coins`, `sparkles-off`/`wand`, `crosshair`, `copy`, `check`.

#### [MODIFY] [index.html](file:///C:/Users/HP/cue/renderer/index.html)
- Strip all emojis from `.s-tab` buttons (`Keys`, `Brain`, `Audio`, `Style`, `Display` with `<span class="ic"></span>` Lucide SVGs).
- Streamline `#toolbar` into a compact `36px` instrument pill (`drag dots`, active **Mode selector** button + clean in-DOM mode menu, primary **Run** button, **Watch** toggle, **Listen** toggle, **Settings**, **Hide**, **Quit`).
- Remove the 7-button wrapping `#action-row`; move mode switching into the clean single-click mode selector (keeping all global hotkeys `Ctrl+Shift+Q`, `Ctrl+Shift+D`, `Ctrl+Shift+W`, `Ctrl+Enter` working identically!).
- Add a sensitivity selector (`Quiz / Text`, `Balanced`, `Major changes`) and `Fast model for auto-watch` toggle inside Settings -> Brain -> Auto-Screen Watcher.

#### [MODIFY] [styles.css](file:///C:/Users/HP/cue/renderer/styles.css)
- Replace Cluely purple/mauve/blue variables with the Matte Obsidian + Warm Instrument Amber token system above.
- Reduce `#messages` prose from `20px` -> `14px` (`line-height: 1.52`) for crisp, high-density scanning during quizzes and pair debugging.
- Keep the expanded `680px` Brain Settings modal, 2-column top cards, search filter, and tall session list.

#### [MODIFY] [permissions.html](file:///C:/Users/HP/cue/renderer/permissions.html)
- Replace the 3 remaining emojis (`🔐`, `🎙️`, `🖥️`) with inline monochrome SVGs and matching obsidian tokens.

---

### Component 4 (Stage 2 - Executed After Stage 1 Verification): Shared Brain Hub & 24/7 Guided Screen Pilot

#### [NEW] Shared Brain Hub (`C:\Users\HP\.agy-brain-hub\` + shared Node package `C:\Users\HP\agy-brain-hub\`)
- **`hub-store.js`:** Append-only `sessions.jsonl` + distilled `shared-memory.md` + `app-guides.json` with atomic writes and file watching (`fs.watch`) so Cue, Pilot, and future apps stay live-synced.
- **`agy-bridge.js`:** Read-only reader for Antigravity CLI's `conversation_summaries.db` + `.md` artifacts (shared directly by both Cue and Pilot) plus a safe rolling summary sync file that Antigravity CLI reads via workspace context without modifying AGY's private SQLite DB.
- **`local-api.js` (optional localhost HTTP/IPC service on `127.0.0.1`):** Clean REST/JSON endpoint (`GET /memory/search`, `POST /memory/log`, `GET /context/active`) so non-Node future apps in your pool (Flutter, Python, web tools) can also share the exact same synced brain!

#### [NEW] Replicated Sister App (`C:\Users\HP\pilot\`)
- **`src/app-watcher.js`:** On-demand task/form session watcher (activated only when you start a guided task or form-fill session, `$0/hr` when idle) tracking active Windows foreground window title/executable + a lightweight local ring buffer of recent screen states.
- **`src/uia-inspector.ps1` / `src/uia-bridge.js`:** Lightweight Windows UI Automation (`UIAutomationClient`) reader extracting clickable controls and exact screen bounding rects from the active window for pixel-accurate Set-of-Mark annotations (`[1]`, `[2]`, `[3]`).
- **`src/spotlight-overlay.js` + `renderer/overlay.html`:** Full-screen transparent, click-through overlay window spanning the target monitor that draws animated spotlight rings, step numbers (`Step 1 of 4`), and concise tooltips directly over target buttons or form fields in any app.
- **`src/mouse-agent.js`:** Guarded Windows `user32.dll` (`SetCursorPos` / `SendInput`) smooth-path cursor mover and clicker with:
  - Hardwired `Esc` + physical mouse-movement (`> 40px`) emergency kill switch.
  - Default **Confirm-Before-Click** gate (highlights target + moves cursor -> user confirms with `Enter` / voice `"click"`).
  - Hard safety filter blocking clicks on password inputs, checkout/payment labels, system admin prompts, and destructive dialogs without manual user override.
- **`src/voice-assistant.js` + `src/voice-speaker.js` (Google Assistant / Siri Style Two-Way Voice):**
  - **Voice Input:** Push-to-Talk (`Alt+Space`) + optional Hands-Free voice loop while an active form/guide session is running.
  - **Spoken Voice Speaker (TTS):** Reads concise next steps and answers out loud using zero-cost Windows/Chromium natural voices (`speechSynthesis` with voice picker and speed control, plus optional cloud TTS hook later), so even if a screen coordinate is off by a few pixels, Pilot talks you straight to the exact button or form field.
  - **Barge-in & Mute:** Instant speech cancellation the moment you start speaking, press `Esc`, or toggle Mute, plus automatic distillation of completed steps back into the Shared Brain Hub.

---

## Verification Plan

### Automated Tests (Stage 1)
Run inside `C:\Users\HP\cue`:
1. `node --check main.js preload.js src/screen.js src/screen-watcher.js src/store.js renderer/renderer.js`
2. `node verify.js` -> must report `All checks passed: true` (`5/5`).
3. `npm test` -> all `302` baseline tests plus new tests in:
   - `test/screen-watcher.test.js`: unit tests for `computeRegionDiff` proving a small 2-line text swap inside a `160x90` mock quiz card triggers reliably while a taskbar clock tick in the bottom `6%` or single-tile mouse cursor move is ignored.
   - `test/renderer-minimal-ui.test.js`: automated check asserting **0 emojis** (`/\p{Extended_Pictographic}/u`) remain in `renderer/index.html`, `renderer/renderer.js`, and `renderer/permissions.html`, and **0 em-dashes** across all edited files.
4. `Select-String` zero em-dash verification across all new and edited files.

### Manual Verification (Stage 1 - User Desktop)
1. Run `npm start` in `C:\Users\HP\cue`.
2. Open a live quiz or web page with a `<select>` dropdown open:
   - Click Cue's **Solve** button or press `Ctrl+Shift+Q` -> confirm the browser dropdown does **not** close and Chrome does not lose focus.
   - Click Cue's text composer while a dropdown is open -> confirm Cue captured the screenshot *before* focusing so the open dropdown is visible to the AI.
3. Toggle **Watch** ON (`Ctrl+Shift+W`) on a multi-question quiz -> advance from Question 1 to Question 2 -> confirm Cue detects the text change within `~2s` and responds cleanly.
4. Open Settings -> confirm zero emojis across all tabs, smooth dropdowns that never collapse, and clean minimal obsidian/amber visual hierarchy.

### Automated & Manual Verification (Stage 2)
- Unit tests for `agy-brain-hub` two-way sync (`log -> query -> reload -> AGY read-only merge`), `uia-bridge` bounding-box normalization across DPI scales, and `mouse-agent` safety filter & kill-switch triggers.
- Live guided walkthrough test on a real desktop app (e.g. VS Code / Notepad / Browser) verifying spotlight ring alignment, Confirm-Before-Click, and instant `Esc` abort.

---

## Locked Decisions (Confirmed by User)

- **Execution order:** Ship and verify **Stage 1** in `C:\Users\HP\cue` first, then build **Stage 2** (`C:\Users\HP\.agy-brain-hub` + `C:\Users\HP\pilot`) immediately after.
- **Minimal visual system (Cue v2):** Matte Obsidian + Warm Instrument Amber (`#111315` / `#171A1E` surfaces, `#E5A93B` primary accent, `IBM Plex Sans` + `IBM Plex Mono`, zero emojis, slim `36px` floating bar + single Mode selector).
- **Stage 2 activation & voice:** Activated on demand (e.g., form filling or app walkthrough sessions, `$0/hr` idle) with **Google Assistant / Siri-style spoken TTS output** (`src/voice-speaker.js`, natural voice + instant barge-in interruption + Mute toggle) so Pilot talks you through each step even when screen coordinates shift.
- **Stage 2 mouse safety default:** Visual Spotlight Guide + **Confirm-Before-Click** mouse assist (highlights exact UI Automation target, moves/clicks only after explicit confirmation, `Esc` or mouse movement aborts instantly).
- **Stage 2 workspace layout:** `C:\Users\HP\pilot` (replicated on-demand guided assistant app) + `C:\Users\HP\.agy-brain-hub` (shared synced memory hub for Cue, Pilot, and upcoming apps).

Ready to execute **Stage 1** as soon as you approve this plan.
