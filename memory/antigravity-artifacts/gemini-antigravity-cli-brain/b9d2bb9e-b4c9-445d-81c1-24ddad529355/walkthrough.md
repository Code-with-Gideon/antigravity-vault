# Cue Brain HUD Walkthrough

Your `cue` desktop HUD at `C:\Users\HP\cue` has been upgraded from a generic meeting assistant into a personalized overlay that reads from Antigravity's brain sessions, your curated memory playbooks, and a continuous screen watcher built for quizzes, lectures, pair debugging, client calls, and meetings.

## The Big Picture (Sayed Protocol)

Think of the upgrade like hiring a sharp co-pilot who carries two things:

1. **A curated binder (`src/brain-memory.js` + `memory/*.md`):** Instead of starting every call or quiz from zero, the app pulls only the most relevant snippets from Antigravity's recent brain sessions (`~/.gemini/antigravity-cli/brain/`), your `GEMINI.md` rules, your selected markdown playbooks, and any pinned notes you type in Settings. Everything is scored locally in pure Node.js and capped to a strict `3200`-character budget so cloud requests stay fast and focused.
2. **A motion-detector camera (`src/screen-watcher.js`):** Rather than waiting for microphone audio or manual clicks, a background loop inspects screen thumbnails on an interval (`1500ms` to `10000ms`, default `2500ms`), uses a 64-bit perceptual hash (`hashRGBA` + `shouldEmitSlide` from `src/slides.js`) with a 2-frame debounce and configurable cooldown (`4500ms` default), and keeps a fresh screenshot cached in memory. When a quiz slide or stack trace settles on screen, Cue can auto-answer or respond instantly on your prompt.

## What Changed

### 1. Memory Playbooks (`C:\Users\HP\cue\memory\`)
Four starter playbooks are loaded automatically and toggleable individually inside Settings -> `Brain`:
- [01-identity-and-projects.md](file:///C:/Users/HP/cue/memory/01-identity-and-projects.md): Engineering profile, tech stack notes, and communication rules.
- [02-quiz-and-classes.md](file:///C:/Users/HP/cue/memory/02-quiz-and-classes.md): CS, networking, database, and complexity cheat sheet for quizzes and lectures.
- [03-client-calls-and-meetings.md](file:///C:/Users/HP/cue/memory/03-client-calls-and-meetings.md): Consulting discovery, scope control, and objection handling.
- [04-pair-debugging-playbook.md](file:///C:/Users/HP/cue/memory/04-pair-debugging-playbook.md): Live debugging checklist for stack traces, race conditions, UI issues, and HTTP failures.

### 2. Brain Memory Engine ([src/brain-memory.js](file:///C:/Users/HP/cue/src/brain-memory.js))
- `scanAntigravityBrain(brainDir, maxSessions)`: Safely reads markdown artifacts, `.metadata.json` summaries, and `.system_generated/logs/transcript.jsonl` user prompts, wrapping filesystem calls in `try/catch` so permission-locked or malformed session folders never crash the HUD.
- `loadMemoryPlaybooks(memoryDir, globalRulesPath)`: Loads markdown playbooks in `memory/` plus `C:\Users\HP\GEMINI.md`.
- `retrieveBrainContext(...)`: Applies mode affinity boosts (`quiz`/`lecture` boost `02-quiz-and-classes`, `debug` boosts `04-pair-debugging-playbook`, `client`/`say` boost `03-client-calls-and-meetings`, `assist` boosts `01-identity-and-projects`), enforces `selectedPlaybookIds` / `selectedSessionIds` filters, prioritizes `customMemoryText`, and skips `leetcode` mode cleanly.

### 3. Continuous Auto-Screen Watcher ([src/screen-watcher.js](file:///C:/Users/HP/cue/src/screen-watcher.js))
- Runs independently of audio capture so quizzes and code editors work even when no call audio is active.
- `clampWatcherConfig`: Bounds `intervalMs` (`1500`..`10000`, default `2500`), `threshold` (`1`..`20`, default `4`), `cooldownMs` (`2000`..`30000`, default `4500`), and validates `watchMode` (`quiz`, `lecture`, `debug`, `client`, `assist`).
- `createScreenWatcher`: Debounces visual transitions across `REQUIRED_STABLE_FRAMES` (`2`), resets stability state cleanly after each emitted change so subsequent transitions still require 2 frames, enforces cooldown gating before auto-triggering, and caches fresh full-resolution captures for `getFreshScreen(maxAgeMs)`.

### 4. Arena Modes, Cloud Tier & Electron Wiring
- **[src/prompts.js](file:///C:/Users/HP/cue/src/prompts.js) & [src/context.js](file:///C:/Users/HP/cue/src/context.js):** Added `quiz`, `lecture`, `debug`, and `client` modes (`needsScreen: true`, rolling transcript windows `quiz: 6`, `lecture: 10`, `debug: 10`, `client: 14`).
- **[src/store.js](file:///C:/Users/HP/cue/src/store.js):** Defaulted `smart: true` so Cue picks your configured cloud provider's smart model automatically instead of weak local fallback, and persisted `brainMemory` + `screenWatcher` settings while keeping upstream Anthropic/Gemini model ID checks intact.
- **[main.js](file:///C:/Users/HP/cue/main.js) & [preload.js](file:///C:/Users/HP/cue/preload.js):** Exposed `brainState`, `brainRefresh`, `watcherToggle`, `watcherState`, and IPC listeners (`watcher:state`, `watcher:triggered`, `brain:state`). Updated `runFeature(mode, userText, preCapturedImageDataUrl)` to reuse cached watcher frames and inject `retrieveBrainContext`. Registered global shortcuts:
  - `Ctrl+Shift+Q`: Quiz mode (solve on screen)
  - `Ctrl+Shift+D`: Debug mode (live pair-debugging analysis)
  - `Ctrl+Shift+W`: Toggle Continuous Screen Watcher on/off
- **[renderer/index.html](file:///C:/Users/HP/cue/renderer/index.html), [renderer/icons.js](file:///C:/Users/HP/cue/renderer/icons.js), [renderer/styles.css](file:///C:/Users/HP/cue/renderer/styles.css), [renderer/renderer.js](file:///C:/Users/HP/cue/renderer/renderer.js):** Added the toolbar `#watch-btn` toggle, `#brain-badge` indicator, 4 new action pills (`quiz`, `lecture`, `debug`, `client`), and the `Brain` Settings tab for picking playbooks, Antigravity sessions, pinned memory notes, and watcher interval/auto-respond controls. Also ensured `updateTranscriptInterim` and `saveSettings().catch` ordering matches `verify.js`.

## Verification Results

All checks below ran cleanly after the final edit:

1. **Syntax Checks (`node --check`):** Passed with exit code `0` on `src/brain-memory.js`, `src/screen-watcher.js`, `src/prompts.js`, `src/store.js`, `preload.js`, `main.js`, and `renderer/renderer.js`.
2. **UI & Renderer Verifier (`node verify.js`):** `All checks passed: true` (5/5 checks passed, exit code `0`).
3. **Full Test Suite (`npm test`):** `tests 300`, `pass 300`, `fail 0` (`1568.18ms`), including the baseline 290 tests and 10 new tests in [test/brain-memory.test.js](file:///C:/Users/HP/cue/test/brain-memory.test.js) and [test/screen-watcher.test.js](file:///C:/Users/HP/cue/test/screen-watcher.test.js).
4. **Zero Em-Dash Audit:** `Select-String` across `memory/*.md`, `src/brain-memory.js`, `src/screen-watcher.js`, `test/brain-memory.test.js`, `test/screen-watcher.test.js`, `preload.js`, `renderer/icons.js`, `renderer/styles.css`, `src/context.js`, and `src/store.js` reported `EmDashHits: 0`.

## Next Step to Run Live

Launch the app from `C:\Users\HP\cue`:

```powershell
cd C:\Users\HP\cue
npm start
```

Open Settings -> API Keys to add your preferred cloud key (such as Anthropic, Gemini, or OpenAI, since Smart cloud mode is enabled by default), then open Settings -> `Brain` to pick which Antigravity sessions and playbooks Cue draws from. Interactive Electron window launch and live API requests were not executed inside this CLI test pass and will use your configured API key on first run.
