# Stage 1A: Locked v1 Scope, Product Naming & Design Phase 1 Research

> [!IMPORTANT]
> **Gate Status:** Stage 0 architecture (Electron + React/TypeScript + WebGL2 + FFmpeg 9.0.2 + Win32 Input Helper, local-first) is locked. This document locks the exact v1 feature boundaries and completes **Design Phase 1 (Research Before Pixels)**. Zero UI code and zero design tokens are written until you confirm this stage.

---

## 1. Plain-English Summary of Our v1 Studio

Think of v1 as a **clean, focused editing bench** with four connected stations, zero cloud bloat, and zero paywalls:

1. **Record Station:** Captures your screen (full monitor, single window, or drag-box region) without the OS mouse baked in, plus optional webcam, mic, and computer audio, while silently logging every mouse move, cursor shape, click, and shortcut at 120Hz.
2. **Import Station ("Video Uploading"):** Lets you drop any existing video file (`.mp4`, `.mov`, `.mkv`, `.webm`) straight from your PC into a project so you can style, animate, cut, and export it using the exact same studio.
3. **Animation Engine:** Automatically places zoom blocks on your clicks (for recordings), supports manual 2D Zoom (`1.0x` to `4.0x`) and 3D Motion perspective tilt on any clip, smooths jitter with real spring physics (`Tension`, `Friction`, `Mass`), adds directional/zoom motion blur, renders custom HiDPI cursors + click ripples/sounds, and frames your footage on polished backgrounds (rounded corners, shadow, padding, social aspect ratios).
4. **Edit & Export Station:** Multi-track non-destructive timeline (split, trim, delete, clip speed, per-clip cursor toggle, per-clip audio volume, crop tool, camera layout switcher, text/shape/blur/spotlight/callout annotations, shortcut HUD, background music, Undo/Redo) plus deterministic MP4/GIF export up to 4K 60fps.

### Explicit Out-of-Scope for v1 (Kept Clean for Later)
- Paid accounts, watermarks, licensing servers
- Cloud AI Virtual Avatars
- Mobile USB mirroring (iOS/Android)
- Local Whisper AI captions & Smart Cut (planned as a clean plug-in right after core v1 passes verification)

---

## 2. Critical Clarification Check (Zero Oversights)

Before moving to Stage 1B (Design Brief & Tokens), confirm one detail on **"video uploading"**:

- **Interpretation A (Local Video Import - Recommended for v1):** Drag-and-drop / pick an existing video file from your computer into the app to animate, edit, and export locally.
- **Interpretation B (Both Local Import AND Cloud Upload):** Also push the finished exported video to cloud storage (like Cloudflare R2 / S3 / YouTube) to generate a shareable link. *(Warning: requires setting up cloud storage keys, hosting costs, and upload retry handling.)*

### What-If Risk Check on Imported Videos
1. **What if an imported video uses a codec Electron cannot play natively (like 10-bit HEVC, ProRes, or raw MKV)?**
   - *Where it breaks:* Black preview canvas or missing audio track.
   - *How we detect it:* Run `ffprobe` automatically on every dropped file before opening the editor.
   - *Fallback:* Chromium-ready H.264/AAC files open in `< 200ms`. Unsupported codecs trigger an automatic local H.264 edit-proxy conversion inside the project folder (with live % progress + Cancel), leaving the user's original file untouched.
2. **What if the user clicks "Auto-Zoom" on an imported video?**
   - *Reality:* Raw MP4 files contain pixels only, not mouse-click telemetry logs.
   - *Handling:* Never fail silently or show a broken toggle. Display a plain empty-state cue on the Zoom Track: *"Imported video has no click log. Click + Add Zoom or click any spot on the canvas to animate."*

---

## 3. Product Name Proposals (Verified Against `C:\Users\HP\`)

All existing folders in `C:\Users\HP\` were checked (for example, `cue` and `pilot` are already taken). Every candidate below is clean, folder-safe, memorable, and free of generic AI buzzwords:

| Candidate | Folder Path | Feel & Rationale |
| :--- | :--- | :--- |
| **ZoomDeck** *(Recommended)* | `C:\Users\HP\zoomdeck` | Tactile hardware-desk energy (like Stream Deck / edit deck). Immediately signals auto-zoom + timeline editing without sounding like a generic AI clone. |
| **FramePunch** | `C:\Users\HP\framepunch` | Direct filmmaking language ("punching in" on a frame). Sharp, indie-tool personality like HandBrake or ScreenFlow. |
| **PanCut** | `C:\Users\HP\pancut` | Short, two syllables, classic camera-and-edit craft (pan + cut). Clean and easy to remember. |
| **StageClip** | `C:\Users\HP\stageclip` | Creator-friendly name emphasizing turning raw captures into staged, share-ready clips. |

---

## 4. Design Phase 1: Research Before Pixels (`senior-designer`)

### 4.1 Problem, User & Mental Model
- **The Problem:** Recording a clean screen demo takes 2 minutes, yet making it watchable (zooming into tiny UI buttons, hiding shaky cursor drift, blurring private API keys, trimming dead pauses, reformatting for 16:9 or 9:16) takes 45 minutes in traditional NLEs like Premiere or DaVinci Resolve. Existing auto-zoom apps either lock out Windows (Screen Studio) or clutter the workspace with purple upsell prompts, credit walls, and crash-prone exports (FocuSee).
- **Primary User:** Solo software builders, technical educators, product designers, and indie founders working on a Windows desktop/laptop (often dual-monitor, 1080p to 4K) who want studio-grade product demos and tutorials in under 5 minutes.
- **Contexts of Use (Two Distinct Modes):**
  1. **Capture Mode:** High-focus live performance. The recorder UI must stay compact, calm, and completely invisible to the recorded output so the user stays in flow.
  2. **Studio Edit Mode:** Precision desktop session (mouse + keyboard shortcuts). Needs high-contrast visual hierarchy, instant 60fps canvas feedback, readable numeric sliders, and forgiving Undo/Redo.
- **User Mental Model:** **"Directing a smart virtual camera over a framed stage."**
  - The center preview is the physical stage.
  - The bottom timeline tracks are cue strips telling the camera *when* to punch in, tilt in 3D, change webcam layout, show an annotation, or speed up.
  - The right panel is a physical control module strictly scoped to the active tool or selected timeline block.

### 4.2 Competitive Design Evaluation (5 Real Products)

| Product | What Its Design Does Well | Where We Improve on It |
| :--- | :--- | :--- |
| **Screen Studio** | Calm, low-noise dark workspace where footage dominates the viewport and spring motion feels natural on default settings. | Locked to macOS only; limited multi-track annotation and 3D perspective controls. We bring that calm discipline to Windows with full 3D/mask/import power. |
| **FocuSee** | Clear beginner flow from recording straight into auto-zoomed timeline; logical left-rail grouping of Canvas, Cursor, Camera, and Annotations. | Cluttered by purple AI-gradient branding, credit-cost popups inside panels, and hidden precision controls. We strip upsells and surface clean instrument-grade controls. |
| **DaVinci Resolve (Cut Page)** | Dual-timeline precision, rock-solid transport controls, and crisp tabular timecode legibility (`00:00:12:04`). | Overwhelming panel density for quick demos. We borrow its timecode precision and transport clarity while keeping progressive disclosure to at most 2 levels. |
| **Cap** | Fast, minimal capture launcher bar that gets out of the user's way immediately when recording starts. | Thin editing and animation suite. We match its frictionless capture start while backing it with a full multi-track motion studio. |
| **Tella** | Instant layout presets and approachable framing controls for non-editors switching between screen and webcam views. | Cloud-dependent and limited timeline/physics control. We deliver one-click presets locally with full customizability underneath. |

- **Category Conventions Users Expect:**
  - Compact floating capture launcher (Mode + Source + Camera/Audio toggles + Record button + Import button).
  - Three-zone studio layout: **Center Stage Canvas** (largest area), **Bottom Multi-Track Timeline** with playhead + transport controls, **Contextual Right Inspector** paired with a slim left tool rail.
  - Standard NLE keyboard muscle memory (`Space` play/pause, `S` split, `Delete` remove, `Ctrl+Z` / `Ctrl+Y` undo/redo, arrow keys frame step).
- **Our ONE Deliberate Differentiation Point:**
  - **Hardware-Instrument Studio Calm:** Zero purple marketing gradients, zero credit upsells, zero nested SaaS cards. Every surface behaves like a precision broadcast deck: muted dark-neutral matte planes so the user's recorded footage owns 100% of the visual color, tabular numeric readouts beside every slider, and direct on-canvas handles for zoom target, crop, blur, and spotlight regions.

### 4.3 Art Direction From Outside the Algorithmic Pool

1. **Braun Atelier / Dieter Rams Audio Control Decks (1960s-80s Industrial Design)**
   - *What transfers:* Matte charcoal-graphite housing (avoiding pure `#000000` black voids and blue-tinted generic dark modes), subtle 1px milled surface borders, disciplined functional grouping via whitespace rather than heavy boxes, and **one single high-signal accent color** inspired by a camera's physical red-vermilion record tally light.
2. **ARRI / Blackmagic Cinema Monitor Viewfinders & Steenbeck Flatbed Edit Decks**
   - *What transfers:* Footage-first framing where UI chrome recedes completely behind the preview image; ultra-legible monospaced technical HUD metadata (`1920x1080`, `60 FPS`, `2.0x`, `00:14.20`) tucked cleanly into status rails without obstructing the frame.
3. **Swiss Technical Instrument Manuals (Leica / Nagra Field Recorders)**
   - *What transfers:* Plain, front-loaded microcopy ("Split clip", "Export MP4", "Add zoom" instead of hype copy), crisp alignment grids, and direct numeric input next to every visual control.

---

## 5. Stage 1A Confirmation Gate

Before writing **Stage 1B (Full Design Brief, Wireframe Specs & Complete CSS Design Tokens)**, confirm:
1. **Product Name & Folder:** Pick `ZoomDeck` (recommended), `FramePunch`, `PanCut`, `StageClip`, or give your own name.
2. **"Video Uploading" Scope:** Confirm **Local Video Import (A)** only for v1, or **Local Import + Cloud Link Upload (B)**.
3. **Phase 1 Direction Approval:** Confirm the Braun/Cinema-Monitor hardware-desk aesthetic direction and v1 scope above (or tell me anything to change).
