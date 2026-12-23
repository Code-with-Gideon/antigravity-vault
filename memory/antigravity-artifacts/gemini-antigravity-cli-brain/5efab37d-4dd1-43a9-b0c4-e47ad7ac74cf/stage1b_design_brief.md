# Stage 1B: ZoomDeck Design Brief & Complete Design Tokens

> [!IMPORTANT]
> **Deliberation Gate (`senior-designer` Phase 2):** Zero UI code has been written. Every typography, color, spacing, layout, component, onboarding, copy, and motion decision below includes its domain rationale and two rejected alternatives. All contrast numbers were calculated via WCAG 2.1 relative luminance formulas (zero eyeballing). Approve this brief to unlock **Stage 2 (Core Shell & Crash-Safe Project Engine)**.

---

## 0. Plain-English Aesthetic Direction: "Apple Pro-Studio Calm"

Think of the difference between a loud gaming keyboard covered in purple LED strips and a **MacBook Pro Space Black chassis next to a Pro Display XDR**.

In a video editor, the user's screen recording already has bright websites, apps, code editors, and colorful slides. If the editor's own buttons and sidebars glow purple or scream for attention, the screen turns noisy fast. ZoomDeck uses quiet matte graphite surfaces, crisp 1px hairlines, generous alignment, and one single restrained interactive accent so the user's video preview is always the brightest, sharpest thing on the monitor.

---

## 1. Typography

- **Decision:** Two-font pairing bundled locally via `@fontsource` (100% offline, zero web-font flash):
  - **UI & Labels:** `Outfit` (weights `400`, `500`, `600`, `700`): clean geometric Apple-adjacent neutrality with open counters and balanced x-height (`~0.51`), built for sharp readability on Windows DirectWrite displays (user-approved choice).
  - **Technical Readouts & Timecodes:** `JetBrains Mono` (weights `400`, `500`, `font-variant-numeric: tabular-nums`): matched x-height (`~0.55`) for zero-jitter playback timecodes (`00:14.32`), zoom ratios (`2.2x`), frame rates (`60 fps`), and keyboard shortcut badges (`Ctrl+S`).
- **Modular Scale (1.20 Minor Third anchored at 16px, floor 12px, strictly `<= 3` sizes per screen):**
  - `--zd-text-xs: 12px` (line-height `1.35`, letter-spacing `+0.06em` ONLY for short uppercase section labels like `ZOOM`, `CURSOR`, `AUDIO`; normal tracking `0` for lowercase badges/timecodes).
  - `--zd-text-sm: 14px` (line-height `1.40`: inspector controls, timeline labels, buttons, menu items).
  - `--zd-text-base: 16px` (line-height `1.45`, measure `45-68ch`: dialog body copy, empty states, error explanations).
  - `--zd-text-lg: 20px` (line-height `1.15`, weight `600`: modal headings, Launcher header).
  - **Per-Screen Size Cap:** Studio Editor uses `12px`, `14px`, `16px` (3 sizes max). Capture Launcher & Export Sheet use `12px`, `16px`, `20px` (3 sizes max). Hierarchy combines size + weight (`400/500` vs `600`) + color (`neutral-100` vs `neutral-300` vs `neutral-400`).
- **Rejected Alternatives:**
  1. *Apple SF Pro:* Rejected because Apple's font license prohibits bundling SF Pro inside a Windows Electron app, causing silent fallback to Segoe UI or Arial.
  2. *Inter / Geist:* Rejected because both are generic AI-template defaults that flatten brand character and are explicitly banned under our studio checklist.

---

## 2. Color System (Mathematically Verified WCAG 2.1 AA)

- **Decision:** Strictly **3 color families**, zero decorative gradients, zero pure `#000000` black voids:
  1. **10-Shade Cool-Graphite Neutral Scale** (Space-Black anodized aluminum matte tiers) so the canvas well (`#0C0D10`), panels (`#141518`), elevated cards (`#1C1E22`), and interactive controls (`#25282E`) separate cleanly without heavy borders.
  2. **Primary CTA & One Chromatic Accent:**
     - Primary non-record action button (`Export MP4`, `Apply`): **Apple Alabaster `#F3F4F6`** with dark ink `#111214` (quiet monochrome authority).
     - **One Chromatic Accent (rarest color on screen):** Flat **Studio Signal Blue `#409CFF`** strictly for active focus rings, active timeline playhead/selection, active toggle fill, and active slider progress track.
  3. **Conventional Semantic Tokens (always paired with an icon or text label, never color alone):**
     - Record / Destructive: `#C8282E` solid REC button fill (`#F8F9FA` label), `#FF6368` red tally dot & error text.
     - Success: `#34D07B` (export completed, audio ready).
     - Warning: `#F5A623` (proxy transcoding needed, low disk space).
  - **Timeline Track Coding (muted studio tints + icon + track name, never raw neon):**
    - Video Clip: `#25282E` fill / `#757B8C` border
    - 2D Zoom Block: `#1E3A5F` fill / `#409CFF` selected ring
    - 3D Motion Block: `#1D434A` fill / `#4AC8DC` selected ring
    - Annotation / Mask Block: `#4A3818` fill / `#F5A623` selected ring
    - Background Audio Block: `#1A4030` fill / `#34D07B` selected ring

### Verified WCAG 2.1 Contrast Matrix (Computed, Not Eyeballed)

| Pair | Foreground | Background | Calculated Ratio | Min Required | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Primary text on Panel Base | `#F3F4F6` | `#141518` | **16.59 : 1** | 4.5 : 1 | PASS |
| Primary text on Elevated | `#F3F4F6` | `#1C1E22` | **15.17 : 1** | 4.5 : 1 | PASS |
| Primary text on Control | `#F3F4F6` | `#25282E` | **13.42 : 1** | 4.5 : 1 | PASS |
| Secondary text on Panel Base | `#A1A6B3` | `#141518` | **7.50 : 1** | 4.5 : 1 | PASS |
| Secondary text on Control | `#A1A6B3` | `#25282E` | **6.06 : 1** | 4.5 : 1 | PASS |
| Muted text on Control | `#9096A4` | `#25282E` | **4.98 : 1** | 4.5 : 1 | PASS |
| Primary Alabaster CTA | `#111214` | `#F3F4F6` | **17.03 : 1** | 4.5 : 1 | PASS |
| Studio Blue on Panel Base | `#409CFF` | `#141518` | **6.45 : 1** | 4.5 : 1 | PASS |
| Dark Ink on Studio Blue | `#0B0D10` | `#409CFF` | **6.87 : 1** | 4.5 : 1 | PASS |
| White on Record Red Button | `#F8F9FA` | `#C8282E` | **5.24 : 1** | 4.5 : 1 | PASS |
| Record Red Text on Elevated | `#FF6368` | `#1C1E22` | **5.75 : 1** | 4.5 : 1 | PASS |
| Success Green on Panel Base | `#34D07B` | `#141518` | **9.09 : 1** | 4.5 : 1 | PASS |
| Warning Amber on Panel Base | `#F5A623` | `#141518` | **9.01 : 1** | 4.5 : 1 | PASS |
| Interactive Control Border | `#757B8C` | `#25282E` | **3.49 : 1** | 3.0 : 1 | PASS |
| Focus Ring on Canvas Well | `#409CFF` | `#0C0D10` | **6.86 : 1** | 3.0 : 1 | PASS |
| Timeline Clip Labels (all 4 tracks) | `#F3F4F6` | Track Fills | **9.77 to 10.48 : 1** | 4.5 : 1 | PASS |

- **Rejected Alternatives:**
  1. *FocuSee-style purple/violet gradients:* Rejected explicitly by user and studio anti-slop rules; competes visually with user screen footage and reads like generic AI SaaS.
  2. *Light-mode white studio canvas:* Rejected because bright white panels around a dark or mixed screen recording cause eye fatigue and distort perceived shadow/background contrast during color/frame styling (standard across Final Cut Pro, Screen Studio, and DaVinci Resolve).

---

## 3. Spacing & Shape

- **Decision:** Strict **8px spacing grid** with **4px** fine sub-step (`4, 8, 12, 16, 20, 24, 32, 40`). Within-group gaps (`8px` between a label and its slider, `4px` between tight icon buttons) are always visibly tighter than between-group gaps (`20px` or `24px` between inspector sections) for Gestalt proximity.
- **Intentional Differentiated Radius Scale (never uniform everywhere):**
  - Modal sheets & floating launcher window: `16px`
  - Project cards & canvas dropzone containers: `12px`
  - Primary & secondary buttons, segmented track containers: `8px`
  - Inputs, dropdowns, timeline clips, keycap badges: `6px`
  - Toggles, recording bar pill, status badges: `9999px`
- **Minimum Hit Targets:** Every clickable icon button, transport control, and timeline tool button is at least `36px x 36px` (desktop pointer precision) with primary CTAs at `44px` height (`>= 44px` on all launcher/modal primary actions).
- **Rejected Alternatives:**
  1. *Uniform `12px` border-radius on all controls and nested cards:* Rejected because nested identical radii make panels look puffy and blur visual hierarchy.
  2. *Sharp `0px-2px` industrial brutalist corners:* Rejected because it breaks the calm, precision-machined Apple hardware feel requested by the user.

---

## 4. Layout & Navigation (5 Core Screens + Responsive Safeguards)

### Screen 1: Capture Launcher & Project Hub (`960 x 620` compact desktop window)
- **Billboard Test (obvious in 2 seconds):** Left/top half starts a capture or drops a local video; bottom/right shows saved projects.
- **Visual Hierarchy:**
  - **1st:** Primary action bar: 3 capture mode toggles (`Full Screen`, `Window`, `Region`) + `Start Recording` (Record Red `#C8282E`, `44px` tall) + `Import Video` (Alabaster outline/dropzone).
  - **2nd:** Compact inline source strip: Webcam selector, Mic selector (with live audio level meter bar), System Audio toggle.
  - **3rd:** Recent Projects grid (equal-sized 16:9 thumbnail cards showing project name, duration in mono, last opened date, search filter, and hover delete/open-folder actions).

### Screen 2: Floating Recording Bar & Countdown Overlay (Excluded from Capture)
- **Visual Hierarchy:**
  - **1st:** Live pulsing red tally dot + tabular mono elapsed timer (`01:24`) + `Stop` button (largest target, Fitts's Law).
  - **2nd:** `Pause`, `Restart`, and `Cancel` icon-with-tooltip controls.
  - **Hardware Safeguard:** Window applies `WDA_EXCLUDEFROMCAPTURE` on Windows so it NEVER appears inside the recorded video. Pre-record shows a crisp 3-2-1 center-screen countdown before capture begins.

### Screen 3: Main Studio Editor (Full Window, Responsive `min-width: 1024px`)
- **Spatial Architecture (4 non-overlapping zones):**
  1. **Top Header Bar (`48px` tall):** Back to Hub, inline editable Project Title, Undo/Redo buttons (`Ctrl+Z`/`Ctrl+Y`), Aspect Ratio quick pill (`Auto / 16:9 / 9:16 / 1:1 / 4:3`), Inspector Collapse toggle (`Ctrl+\`), and primary **`Export Video`** CTA (Alabaster `#F3F4F6`, top-right anchor).
  2. **Left Tool Rail (`68px` wide):** Uniform `lucide-react` (`1.75px` stroke) icon + crisp `12px` visible label underneath (never mystery unlabeled icons!) for the 6 studio modules: `Canvas`, `Zoom`, `Cursor`, `Camera`, `Annotate`, `Audio`.
  3. **Center Stage Preview Canvas (minimum 55% of viewport area):** Neutral `#0C0D10` well framing the live 60fps WebGL2 composition. Supports direct on-canvas clicking/dragging to pick zoom focus target, drag annotations/blur/spotlight boxes, or resize webcam PiP. Subtle mono status pill at bottom-left (`1920x1080 • 60 fps • 100%`).
  4. **Contextual Right Inspector (`280px` wide, collapsible):** Displays ONLY controls for the active tool rail tab OR the currently selected timeline block (strict progressive disclosure `<= 2` levels; never stacks all 6 tool panels at once). Every slider has a direct editable mono numeric readout beside it.
  5. **Docked Bottom Multi-Track Timeline (`220px` default, draggable splitter `160px-380px`):**
     - **Transport Bar (`40px`):** Play/Pause (`Space`), Step Frame (`<-`/`->`), mono playhead/total timecode (`00:08.40 / 01:15.00`), `Split Clip (S)`, `Add Zoom (Z)`, `Crop`, Delete (`Del`), Timeline Zoom slider.
     - **Track Lanes (scrollable, snap-aligned):**
       1. `Video` (clips with speed badge `1.5x`, cursor/audio indicators)
       2. `Zoom & 3D` (blue 2D zoom blocks, teal 3D motion blocks)
       3. `Camera` (layout segment blocks, shown when webcam track exists)
       4. `Annotations` (amber text/shape/blur/spotlight/callout blocks)
       5. `Shortcuts` (recorded keystroke events, shown on screen recordings)
       6. `Music` (green background audio track with waveform + fade handles)

### Screen 4: Inline Crop & Custom Camera Layout Mode
- Opens directly on the Center Stage Canvas (no disorienting window navigation) with darkened outside scrim, aspect-ratio presets (`16:9`, `9:16`, `1:1`, `4:3`, `Free`), draggable 8-point handles, and a clear bottom confirmation bar (`Cancel` / `Apply Crop`).

### Screen 5: Export Modal Sheet (`640px` centered sheet)
- **1st:** Output preview summary (resolution, aspect ratio, duration, estimated file size, hardware encoder badge like `GPU H.264`).
- **2nd:** Clean form controls with visible labels: File Name, Save Folder picker, Format (`MP4` / `GIF`), Resolution (`480p`, `720p`, `1080p`, `2K`, `4K`, `Original`), Frame Rate (`24`, `30`, `60 fps` for MP4; `10`, `15`, `24 fps` for GIF), Quality (`Balanced`, `High`, `Studio`).
- **3rd:** Primary `Export MP4` button (switches to deterministic `%` progress bar + ETA + safe `Cancel Export` during render, then post-export `Open Folder` and `Copy File`).

- **What-If Layout Risk Check (Small Laptop DPI):** On a 1366x768 laptop at 125% scaling (~1092x614 logical px), fixed sidebars would crush the preview. Solution: Right inspector collapses cleanly to a toggle drawer below `1180px` and timeline compresses to `172px`, preserving `>= 55%` viewport area for the video canvas.
- **Rejected Alternatives:**
  1. *Camtasia-style top multi-row ribbon toolbar:* Rejected because horizontal ribbons eat vertical canvas height on widescreen 16:9 laptops.
  2. *Premiere-style detached floating sub-windows:* Rejected because overlapping panels confuse solo creators and slow down 5-minute demo workflows.

---

## 5. Components, Iconography & Full State Matrix

- **Single Icon Library:** `lucide-react` strictly at `1.75px` stroke weight (`16px` inline, `20px` rail/transport). Zero mixed icon packs.
- **Required States Across Every Screen:**

| Screen / Flow | Empty State (What + Why + Action) | Loading State (`<1s` / `1-10s` / `>10s`) | Error State (Plain, Specific, Recoverable) |
| :--- | :--- | :--- | :--- |
| **Project Hub** | *"No projects yet. Record your screen or drop a video file to start your first edit."* -> Buttons: `Record Screen` & `Import Video`. | `1-10s`: Content-shaped 16:9 skeleton cards matching exact grid geometry (zero spinners). | *"Could not open project file. A backup from 2 minutes ago is available."* -> Button: `Restore Backup`. |
| **Import Video** | Dashed drop area: *"Drop MP4, MOV, MKV, or WebM here, or browse your PC."* | `<1s`: Instant open for H.264. `>10s` (proxy convert): Exact `%` bar + ETA + `Cancel Import`. | *"This video has no readable video track (corrupted header)."* -> Button: `Choose Another File`. |
| **Zoom Track (Imported Video)** | *"Imported video has no click log. Click + Add Zoom or double-click the preview to create a zoom."* | None needed (instant). | *"Zoom blocks cannot overlap. Drag the edge to adjust timing."* (inline toast + Undo). |
| **Studio Editor (No Selection)** | Right inspector defaults cleanly to active tool rail tab (starts on `Canvas`) so the panel is never an empty dead void. | `1-10s`: Canvas skeleton frame + waveform shimmer while probing streams. | *"Hardware capture fell back to DXGI mode after window capture closed."* (non-blocking info banner). |
| **Export Sheet** | N/A (pre-filled with project title + Videos folder). | `>10s`: Frame counter (`412 / 1800 frames`), `%` progress bar, ETA, active encoder badge, and `Cancel Export`. | *"Export stopped: less than 500 MB free on drive C:. Free space or choose another folder."* -> Button: `Change Folder`. |

- **Undo Over Confirmation Dialogs:** Deleting a timeline clip, zoom block, or annotation executes immediately with an `Undo` toast (`Ctrl+Z`), avoiding annoying "Are you sure?" popups. Only permanent deletion of a full project folder from disk requests explicit confirmation.
- **Rejected Alternatives:**
  1. *Generic spinning circles for project loading and export:* Rejected because spinners hide progress on multi-minute renders and violate Nielsen's response-time rules.
  2. *Confirmation modals on every timeline cut/delete:* Rejected because editors perform dozens of rapid edits per minute; non-destructive Undo is faster and safer.

---

## 6. Onboarding (Activation in Under 60 Seconds)

- **Activation Moment:** Seeing your first recorded (or imported) video playing inside the Studio Canvas with a smooth zoom animation applied.
- **Shortest Path:** App opens straight into Screen 1 (Capture Launcher + Import Dropzone) with zero signup, zero license key screen, and zero multi-slide onboarding carousel.
- **Contextual Permissions:** Microphone and webcam devices are queried only when the user enables those toggles, not on cold launch.
- **Endowed Progress for First-Time Users:** When the user finishes their very first recording, the editor pre-populates auto-zoom blocks and a clean default canvas frame immediately so the video already looks 80% finished the second the editor opens.
- **Rejected Alternatives:**
  1. *5-screen welcome tutorial carousel:* Rejected (NN/g study shows zero retention gain and high skip frustration).
  2. *Blank Premiere-style empty workspace with "File -> New Sequence" dialog:* Rejected because beginners freeze when forced to pick sequence codecs before seeing their video.

---

## 7. Voice & Microcopy Chart

| Situation | Tone | Do Write | Never Write |
| :--- | :--- | :--- | :--- |
| **Primary Buttons** | Direct verb + object | `Start Recording`, `Import Video`, `Add Zoom`, `Split Clip`, `Export MP4` | `Get Started!`, `Submit`, `Supercharge Video` |
| **Inspector Labels** | Concrete, short, visible | `Zoom Level`, `Corner Radius`, `Motion Blur`, `Playback Speed` | Placeholder-only inputs or vague labels like `Magic Smoothness` |
| **Status / Progress** | Factual, tabular numbers | `Exporting 1080p 60fps • 42% (18s left)` | `Hang tight! Working our magic...` |
| **Errors** | Calm, serious, actionable | `Drive C: is low on space (320 MB free). Pick another save folder.` | `Oops! Something went wrong :(` |

- **Rejected Alternatives:**
  1. *Playful consumer banter ("Boom! Your masterpiece is cooking!"):* Rejected because it clashes with calm Apple pro-studio polish and becomes irritating after the third export.
  2. *Raw FFmpeg technical errors exposed directly to users:* Rejected because exit code `-1094995529` tells the user nothing about how to fix the issue (we log raw FFmpeg stderr to a debug log file while showing plain English in the UI).

---

## 8. Purposeful Motion Specs

Only **4 functional micro-interactions** in the UI chrome (video canvas motion itself runs on our dedicated 240Hz spring physics solver):

1. **Inspector Panel Switch:** `180ms cubic-bezier(0.16, 1, 0.3, 1)` opacity + subtle `4px` translateY.
2. **Modal Sheet Enter / Exit:** Enter `220ms cubic-bezier(0.16, 1, 0.3, 1)` scale `0.98 -> 1`; Exit faster `150ms cubic-bezier(0.4, 0, 1, 1)`.
3. **Timeline Magnetic Snap Indicator:** Instant crisp `1px` Studio Blue vertical guide + `140ms` opacity fade on release.
4. **Live Recording Tally Dot:** `1200ms ease-in-out` subtle opacity pulse (`1.0 -> 0.45 -> 1.0`) while actively recording.

- **Reduced Motion (`prefers-reduced-motion: reduce`):** Replaces all UI translations/scales with `120ms` opacity cross-fades and switches the recording tally pulse to a static solid red indicator. Zero linear UI easing; zero bounce defaults.
- **Rejected Alternatives:**
  1. *Bouncy spring animations on every toolbar button:* Rejected because repetitive bounces slow down rapid NLE clicking and look cartoonish.
  2. *Zero UI transitions:* Rejected because abrupt modal jumps and missing timeline snap cues weaken spatial clarity.

---

## 9. Complete Production Design Tokens (`src/renderer/styles/tokens.css`)

```css
:root {
  /* === Typography === */
  --zd-font-sans: 'Outfit', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
  --zd-font-mono: 'JetBrains Mono', ui-monospace, 'Cascadia Code', monospace;

  --zd-text-xs: 0.75rem;     /* 12px - floor, section labels & badges */
  --zd-text-sm: 0.875rem;    /* 14px - inspector controls & buttons */
  --zd-text-base: 1rem;      /* 16px - dialogs, empty states, body */
  --zd-text-lg: 1.25rem;     /* 20px - window & modal headings */

  --zd-leading-tight: 1.15;
  --zd-leading-snug: 1.35;
  --zd-leading-normal: 1.45;
  --zd-tracking-caps: 0.06em;

  /* === Neutral Graphite Scale (Apple Space-Black Matte) === */
  --zd-neutral-950: #0C0D10; /* Canvas stage well (never #000) */
  --zd-neutral-900: #141518; /* Window & panel base */
  --zd-neutral-850: #1C1E22; /* Elevated cards & track lanes */
  --zd-neutral-800: #25282E; /* Interactive control fill */
  --zd-neutral-750: #2E323A; /* Control hover & structural hairline */
  --zd-neutral-600: #4A4F5C; /* Disabled state & muted rules */
  --zd-neutral-500: #757B8C; /* Interactive border (>= 3.49:1 on 800) */
  --zd-neutral-400: #9096A4; /* Muted metadata text (>= 4.98:1 on 800) */
  --zd-neutral-300: #A1A6B3; /* Secondary label text (>= 6.06:1 on 800) */
  --zd-neutral-100: #F3F4F6; /* Primary text & Alabaster CTA fill */
  --zd-ink-on-light: #111214; /* Ink on Alabaster CTA (17.03:1) */

  /* === Single Chromatic Accent (Rarest Color on Screen) === */
  --zd-accent: #409CFF;       /* Focus ring, active playhead, slider fill */
  --zd-accent-hover: #5AA9FF;
  --zd-accent-subtle: rgba(64, 156, 255, 0.16);
  --zd-ink-on-accent: #0B0D10; /* 6.87:1 */

  /* === Semantic Status Tokens (Always Paired with Icon/Label) === */
  --zd-record-fill: #C8282E;  /* Solid REC CTA (5.24:1 with #F8F9FA) */
  --zd-record-hover: #DC3138;
  --zd-record-ink: #F8F9FA;
  --zd-danger-text: #FF6368;  /* 5.75:1 on elevated */
  --zd-success: #34D07B;      /* 9.09:1 on base */
  --zd-warning: #F5A623;      /* 9.01:1 on base */

  /* === Timeline Track Semantic Tints (All Text >= 9.7:1) === */
  --zd-track-video-bg: #25282E;
  --zd-track-zoom-bg: #1E3A5F;
  --zd-track-3d-bg: #1D434A;
  --zd-track-3d-ring: #4AC8DC;
  --zd-track-annotate-bg: #4A3818;
  --zd-track-audio-bg: #1A4030;

  /* === Semantic Surface & Border Aliases === */
  --zd-bg-well: var(--zd-neutral-950);
  --zd-bg-panel: var(--zd-neutral-900);
  --zd-bg-elevated: var(--zd-neutral-850);
  --zd-bg-control: var(--zd-neutral-800);
  --zd-bg-control-hover: var(--zd-neutral-750);
  --zd-border-subtle: rgba(255, 255, 255, 0.08);
  --zd-border-interactive: var(--zd-neutral-500);
  --zd-text-primary: var(--zd-neutral-100);
  --zd-text-secondary: var(--zd-neutral-300);
  --zd-text-muted: var(--zd-neutral-400);

  /* === Spacing Scale (8px Grid, 4px Fine) === */
  --zd-space-1: 4px;
  --zd-space-2: 8px;
  --zd-space-3: 12px;
  --zd-space-4: 16px;
  --zd-space-5: 20px;
  --zd-space-6: 24px;
  --zd-space-8: 32px;
  --zd-space-10: 40px;

  /* === Differentiated Radii === */
  --zd-radius-input: 6px;
  --zd-radius-clip: 6px;
  --zd-radius-button: 8px;
  --zd-radius-card: 12px;
  --zd-radius-sheet: 16px;
  --zd-radius-pill: 9999px;

  /* === Elevation (Subtle Matte Depth, Zero Neon Glow) === */
  --zd-shadow-floating: 0 12px 32px rgba(0, 0, 0, 0.45), 0 0 0 1px rgba(255, 255, 255, 0.08);
  --zd-shadow-canvas: 0 24px 64px rgba(0, 0, 0, 0.55);

  /* === Layout Dimensions === */
  --zd-header-h: 48px;
  --zd-rail-w: 68px;
  --zd-inspector-w: 280px;
  --zd-timeline-h: 220px;

  /* === Motion === */
  --zd-ease-out: cubic-bezier(0.16, 1, 0.3, 1);
  --zd-ease-in: cubic-bezier(0.4, 0, 1, 1);
  --zd-dur-fast: 150ms;
  --zd-dur-base: 180ms;
  --zd-dur-sheet: 220ms;
}
```

---

## 10. Stage 1B Approval Gate

Review this design brief and token sheet. Reply **"Approved"** (or list any tweaks to palette, layout, or typography) to unlock **Stage 2: Core Electron Shell, Atomic Project Engine & Hardware Capability Detector** inside `C:\Users\HP\zoomdeck`.
