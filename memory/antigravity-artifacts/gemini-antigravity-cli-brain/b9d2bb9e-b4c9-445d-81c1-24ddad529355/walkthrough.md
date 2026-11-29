# Cue v2, Shared Brain Hub & Pilot Walkthrough (Stages 1 & 2 Complete)

Both Stage 1 polish (`C:\Users\HP\cue`) and Stage 2 (`C:\Users\HP\agy-brain-hub` + `C:\Users\HP\pilot`) are built, wired together, and verified.

## How Everything Fits Together (Simple Picture)

Think of your desktop setup now as a team working off one shared whiteboard:

1. **The Shared Whiteboard (`C:\Users\HP\.agy-brain-hub` + [agy-brain-hub](file:///C:/Users/HP/agy-brain-hub/index.js)):** Every time you ask Cue a question or walk through a form in Pilot, a compact summary gets pinned to `sessions.jsonl`, distilled into `shared-memory.md` and `agy-sync-summary.md`, and served over a local token-protected API on `127.0.0.1:48219`. Antigravity CLI's own `conversation_summaries.db` is kept strictly read-only so nothing can corrupt your AGY history, while Cue, Pilot, and any future app you build share one live memory pool and one reusable user/form profile (`profile.md`).
2. **Cue v2 ([C:\Users\HP\cue](file:///C:/Users/HP/cue/main.js)):** Fixed to always launch at a predictable anchored spot on your primary screen (`Top center` by default, changeable in **Settings -> Display**), with safe drag clamping across monitors, double-click drag handle or `Ctrl+Shift+0` snap-back, and automatic sync into the Shared Brain Hub.
3. **Pilot ([C:\Users\HP\pilot](file:///C:/Users/HP/pilot/main.js)):** Your on-demand guided form & app assistant (`$0/hr` when idle). Launches fixed at `Top right` (so it sits cleanly beside Cue without overlapping). When you open a form or unfamiliar app and start a guide (or press `Alt+Space` to speak), Pilot inspects the foreground app with Windows UI Automation, draws a full-screen click-through **Visual Spotlight** ring over the exact control, talks you through the step out loud like Google Assistant / Siri, and offers safe **Point** and **Confirm & Click** mouse assist with instant `Esc` and physical mouse-movement (`>40px`) abort.

---

## What Was Built & Updated

### 1. Cue v2 Fixed Anchor & Shared Hub Sync (`C:\Users\HP\cue`)
- **[src/window-position.js](file:///C:/Users/HP/cue/src/window-position.js) & [main.js](file:///C:/Users/HP/cue/main.js):** Cue now launches deterministically at a fixed anchor (`top-center`, `top-right`, or `top-left`) inside the primary display's `workArea` instead of restoring stale or off-screen coordinates. Dragging is clamped cleanly across connected displays so the toolbar stays reachable, and double-clicking the drag handle or pressing `Ctrl+Shift+0` snaps Cue right back to its anchor.
- **[renderer/index.html](file:///C:/Users/HP/cue/renderer/index.html) & [renderer/renderer.js](file:///C:/Users/HP/cue/renderer/renderer.js):** Added **Launch position** anchor selector + **Snap now** button under **Settings -> Display**, and wired Cue's answers (non-leetcode) to read from and append synced summaries into `C:\Users\HP\.agy-brain-hub`.

### 2. Shared Synced Brain Hub (`C:\Users\HP\agy-brain-hub` -> `C:\Users\HP\.agy-brain-hub`)
- **[src/hub-store.js](file:///C:/Users/HP/agy-brain-hub/src/hub-store.js):** Append-only `sessions.jsonl`, atomic writes (`tmp` + `rename`) for `shared-memory.md`, `agy-sync-summary.md`, `app-guides.json`, and `profile.md`, plus debounced `fs.watch` live change notifications.
- **[src/agy-bridge.js](file:///C:/Users/HP/agy-brain-hub/src/agy-bridge.js):** Read-only Antigravity CLI `conversation_summaries.db` + brain artifact scanner (`node:sqlite` with system Node subprocess fallback for Electron) merged with cross-app hub logs, saved guides, and shared form profile notes.
- **[src/local-api.js](file:///C:/Users/HP/agy-brain-hub/src/local-api.js):** Token-protected loopback HTTP JSON API (`127.0.0.1:48219`, token stored in `C:\Users\HP\.agy-brain-hub\hub-token`) with `/health`, `/memory/search`, `/memory/log`, `/context/active`, `/guides`, and `/profile` so any future Flutter, Python, web, or Node app in your pool can plug straight into the same synced brain.

### 3. Pilot On-Demand Voice & Screen Guide (`C:\Users\HP\pilot`)
- **[src/store.js](file:///C:/Users/HP/pilot/src/store.js) & [src/window-position.js](file:///C:/Users/HP/pilot/src/window-position.js):** Auto-imports your existing API key read-only from Cue's `cue-data.json` on first run if Pilot's own key is empty, and launches at a fixed `top-right` anchor (`Ctrl+Alt+0` or double-click drag handle to snap back).
- **[src/uia-inspector.ps1](file:///C:/Users/HP/pilot/src/uia-inspector.ps1) & [src/uia-bridge.js](file:///C:/Users/HP/pilot/src/uia-bridge.js):** Real Windows `UIAutomationClient` inspector extracting foreground app controls (`Button`, `Edit`, `ComboBox`, `CheckBox`, `RadioButton`, `Hyperlink`, `TabItem`, `MenuItem`, `ListItem`) with DPI-aware coordinate normalization for both overlay DIPs and physical cursor pixels.
- **[src/spotlight-overlay.js](file:///C:/Users/HP/pilot/src/spotlight-overlay.js) & [renderer/overlay.html](file:///C:/Users/HP/pilot/renderer/overlay.html):** Full-screen transparent, click-through overlay rendering Warm Amber spotlight rings, step badges, and callouts directly over the target control (and red manual-only highlights on sensitive controls).
- **[src/mouse-agent.js](file:///C:/Users/HP/pilot/src/mouse-agent.js) & [src/mouse-driver.ps1](file:///C:/Users/HP/pilot/src/mouse-driver.ps1):** Smooth eased cursor glide (`SetCursorPos`) + optional confirmed left click with hard safety blocks on password inputs, payment/checkout controls, destructive delete actions, and Windows Admin/UAC prompts; instant abort via `Esc` during movement or physical mouse nudge `> 40px`.
- **[src/skill-loader.js](file:///C:/Users/HP/pilot/src/skill-loader.js) & `C:\Users\HP\pilot\skills\*.md`:** Attached **28 live skills** (`5` built-in Pilot coaching skills: `Form & Application Coach`, `New App Tutor`, `Design & Creative Studio Guide`, `Dev & Debugging Mentor`, `Everyday Desktop Helper` + `23` read-only installed Antigravity skills from `~/.gemini/config/skills` and `~/.agents/skills`). Pilot auto-matches the active window and what you say, or lets you pin any skill from the top toolbar (`Auto Skill` pill).
- **[renderer/voice-recorder.js](file:///C:/Users/HP/pilot/renderer/voice-recorder.js), [renderer/voice-speaker.js](file:///C:/Users/HP/pilot/renderer/voice-speaker.js), [src/llm.js](file:///C:/Users/HP/pilot/src/llm.js) & [src/guide-engine.js](file:///C:/Users/HP/pilot/src/guide-engine.js):** Replaced the clunky transcribe -> paste -> Start flow with a **hands-free Live Talk conversation loop** ("parent guiding a child"). Click **Talk** (or press `Alt+Space`) once and speak naturally: local RMS Voice Activity Detection stays `$0/hr` during silence, automatically detects when you pause (`~1.15s`), sends your voice + current screenshot + UIA controls + matched skills in **one single multimodal Gemini call**, speaks back warmly with visual landmarks, and automatically resumes listening (`420ms` echo guard) once Pilot finishes speaking. Press `Alt+Space` anytime to interrupt Pilot mid-sentence.
- **[scripts/ensure-electron-acls.js](file:///C:/Users/HP/pilot/scripts/ensure-electron-acls.js):** Automatically applies Windows `RX` sandbox ACLs to `node_modules\electron\dist` on `postinstall` so Pilot never hits the Electron GPU crash.

---

## Verification Results

All automated suites passed with zero failures:

1. **Shared Brain Hub (`C:\Users\HP\agy-brain-hub`):** `npm test` -> `2` passed, `0` failed; initialized live hub directory at `C:\Users\HP\.agy-brain-hub`.
2. **Cue v2 (`C:\Users\HP\cue`):** `node verify.js` -> `5/5` (`All checks passed: true`); `npm test` -> `312` passed, `0` failed (including fixed launch anchor and multi-monitor drag clamping tests in [test/window-position.test.js](file:///C:/Users/HP/cue/test/window-position.test.js)).
3. **Pilot (`C:\Users\HP\pilot`):**
   - Installed `140` packages and applied Windows Electron sandbox ACLs (`ELECTRON_EXE_EXISTS: true`, `SDKS_OK: true`).
   - `node --check` passed on all 18 JS files; PowerShell AST parser reported `0` syntax errors on `uia-inspector.ps1` and `mouse-driver.ps1`.
   - `npm test` -> `8` passed, `0` failed (`156.15ms`), verifying fixed dock positioning, 125% DPI UIA coordinate normalization, safety hard-blocks (passwords/payments/delete), Confirm-Before-Click, `>40px` drift abort, skill auto-matching (`28` discovered skills: `5` Pilot + `23` AGY), single-shot multimodal audio + multi-turn conversation, Cue key fallback, zero emojis, and zero em-dashes.

---

## How to Launch & Use Live

**Launch Cue v2 (fixed Top-Center):**
```powershell
cd C:\Users\HP\cue
npm start
```

**Launch Pilot (fixed Top-Right, sits cleanly beside Cue):**
```powershell
cd C:\Users\HP\pilot
npm start
```

### Key Pilot Controls & Shortcuts
- **Hands-free Live Talk (`Alt+Space` or Talk button):** Click **Talk** once and talk like you are sitting next to a coach. Pause for ~1 second and Pilot looks at your screen, highlights the exact control, talks back, and automatically listens again after speaking.
- **Interrupt / Barge-in (`Alt+Space`):** Cuts off Pilot mid-sentence and immediately listens to your follow-up question.
- **Skills (`Auto Skill` pill in top bar):** Auto-selects the right coaching skill for the app on screen (e.g. `Form Coach`, `Design Guide`, `App Tutor`, plus your 23 Antigravity skills) or lets you pin one manually.
- **Voice shortcuts during guidance:** Just say `"point at it"`, `"click it"`, `"next"`, or `"we're done"`.
- **Snap dock back to fixed corner:** Double-click the drag dots or press `Ctrl+Alt+0` (`Ctrl+Shift+0` in Cue).
- **Emergency stop:** Press `Esc` during any mouse move, nudge your mouse `> 40px`, or press `Ctrl+Shift+Esc`.
- **Fill forms faster:** Open Pilot **Settings -> Brain** and paste your reusable bio/links/education into **Shared User & Form Profile** (saved once to `C:\Users\HP\.agy-brain-hub\profile.md` and shared automatically with Cue and future apps).
