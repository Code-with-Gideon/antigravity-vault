# FocuSee (focusee.ai) Reverse Engineering & Step-by-Step Rebuild Blueprint

> [!IMPORTANT]
> **Stage 0 Status:** Complete reverse-engineering audit based on primary scraped documentation from `focusee.ai` (Home, User Guide, Pricing, Tech Specs, Changelog up to v2.5.3), public user bug reports, and live hardware/toolchain probes on this Windows machine. **Zero code has been written yet.** Every milestone below requires explicit approval and verification before moving forward.

---

## 1. Plain-English Mental Model (How FocuSee Actually Works)

Think of FocuSee like a **film studio mixing desk**, not a phone camera.

When you press Record on a basic screen recorder (like OBS or Windows Snipping Tool), everything gets baked permanently into one flat video file: your raw screen, your jittery mouse cursor, your webcam box, and your voice. Once you hit Stop, you cannot move the webcam, hide the mouse, or smoothly zoom into a click without pixelation.

FocuSee works completely differently. When you press Record, it does **not** zoom your real screen or burn your mouse cursor into the screen pixels. Instead, it quietly captures **five separate raw streams** at the same time into one project folder:

1. **Clean screen video** (recorded with the OS mouse pointer turned off, so no ugly low-res cursor is baked into the pixels).
2. **Separate webcam video** (full raw frame, so you can change its shape, move corners, remove the background, or hide it later).
3. **Separate audio tracks** (your microphone, your computer's speaker audio, and optional mobile audio kept apart so you can adjust each volume independently).
4. **A silent telemetry logbook** (recording every mouse X/Y coordinate, cursor shape like arrow vs hand vs text I-beam, mouse click timestamp, and keyboard shortcut at 60 to 120 times per second).
5. **A single master stopwatch** (keeping all four raw streams locked to the exact same clock).

The moment you hit Stop, the editor loads those raw streams and acts like a **virtual camera operator** reading your logbook:
- Everywhere you clicked or typed, it places a blue zoom block on the timeline.
- It runs your jittery raw mouse path through a **virtual spring** (mass, tension, and friction) so the cursor glides smoothly instead of shaking.
- It draws a crisp vector cursor, click ripple, 3D screen tilt, rounded corners, drop shadow, wallpaper backdrop, spotlight, and webcam layout **live on top** in real time.
- Nothing is permanent until you hit Export.

---

## 2. Hard Reality Check & Blind-Spot Audit (Strict Advisor)

Before building anything, here are the real traps hiding inside "rebuild everything in FocuSee":

### Trap 1: Scope Explosion (35+ Features Across 4 Platforms)
FocuSee v2.5.3 is the result of years of iMobie engineering across Windows, macOS, iOS USB mirroring, Android mirroring, a 3D GPU compositor, local ML models, and a paid cloud backend (cloud AI avatars, cloud transcription, 5 GB video hosting, licensing servers). Trying to build all 35 features in one sweep guarantees a half-finished prototype that breaks on basic recording.

### Trap 2: The Two Bugs That Ruin FocuSee in Real Life
Public user reviews (Reddit, AppSumo, Trustpilot, and FocuSee's own v2.5.x changelog) reveal the exact failure points where FocuSee breaks:
1. **Audio/Video Desync on Long Recordings:** Windows screen capture (`WGC`/`DXGI`) outputs Variable Frame Rate (VFR) frames when the screen sits still, while microphones record at a constant sample rate. Naive timeline slicing or VFR-to-CFR math causes voice and video to drift apart by seconds.
2. **Export Crashes & Lost Projects:** FocuSee's v2.5.1 and v2.5.3 changelogs explicitly patch timeline auto-save concurrency bugs and export crashes/memory leaks on long videos. Users reported losing hours of editing when clicking Export.
3. **Windows Elevated Window Blindness (UIPI):** FocuSee v2.5.2 had to patch a classic Windows pitfall: standard global mouse/keyboard hooks (`WH_MOUSE_LL`) silently stop firing whenever the user clicks inside an app running as Administrator.
4. **Credit-Wall Friction:** FocuSee locks Silence/Filler Cut (1 credit/min), 55-language subtitles, Voice Enhancement, and AI Avatars behind paid cloud credits. **In our rebuild, Silence/Filler Cut, 99-language subtitles (Whisper), Noise Reduction (RNNoise/DeepFilterNet), and Background Removal can run 100% locally for $0.**

### Trap 3: Why a Browser Web App Cannot Rebuild FocuSee
A pure web app (`getDisplayMedia`) is a dead end for a true FocuSee clone because browser sandboxes block:
- Global mouse coordinates, clicks, and cursor icon shapes outside the browser tab (breaks Auto-Zoom and Custom Cursor).
- Global keyboard shortcut capture (breaks Shortcut HUD and Smart Typing Zoom).
- Reliable OS cursor hiding across full-screen/window capture on Windows.
- Always-on-top Teleprompter and Recording Toolbar excluded from screen capture (`WDA_EXCLUDEFROMCAPTURE`).

A real rebuild **must** be a desktop application.

---

## 3. Complete Reverse-Engineered Architecture of FocuSee (v2.5.3)

### 3.1 System Dataflow Architecture

```mermaid
flowchart TD
    subgraph Capture["1. Multi-Stream Capture Layer"]
        Screen["Screen / Window / Region Capture\n(OS Cursor Hidden)"]
        Cam["Webcam Capture\n(Raw Video Stream)"]
        Audio["Audio Capture\n(Mic + System Loopback)"]
        Hooks["Global Input Telemetry (120Hz)\n(Mouse XY, Clicks, Cursor Icon, Keys)"]
        Clock["Single Monotonic Master Clock (QPC)"]
        Clock --> Screen
        Clock --> Cam
        Clock --> Audio
        Clock --> Hooks
    end

    subgraph Storage["2. Crash-Safe Project Bundle"]
        RawFiles["Immutable Media Files\n(screen.mkv, webcam.mkv, mic.wav, sys.wav)"]
        Log["telemetry.jsonl\n(Timestamped Mouse + Key Events)"]
        Proj["project.json\n(Atomic Save + Rolling Backups)"]
    end

    Screen --> RawFiles
    Cam --> RawFiles
    Audio --> RawFiles
    Hooks --> Log

    subgraph Engine["3. Non-Destructive Director & Physics Engine"]
        AutoZoom["Auto-Zoom & Typing Detector\n(Click Clusters + Typing Bursts)"]
        Spring["Spring Physics Solver\n(Tension, Friction, Mass)"]
        EDL["Timeline EDL\n(Cuts, Speeds, Multi-Tracks)"]
        AI["Local AI Workers\n(Whisper STT, VAD Silence/Filler, RNNoise, Segmentation)"]
    end

    Log --> AutoZoom
    AutoZoom --> EDL
    RawFiles --> AI
    AI --> EDL
    EDL --> Spring

    subgraph Render["4. Unified GPU Compositor (WYSIWYG)"]
        Preview["Live 60fps Editor Preview\n(WebGL2 Shader Pipeline)"]
        Export["Deterministic Offline Export\n(WebCodecs / FFmpeg GPU H.264 + GIF)"]
    end

    RawFiles --> Preview
    Spring --> Preview
    Proj --> Preview
    Preview -. "Exact Same Shader Math" .-> Export
```

### 3.2 Complete 8-Domain Feature Inventory (Verified Against Official Docs)

| Domain | Reverse-Engineered Features & Exact Controls | FocuSee Execution | Our Rebuild Execution |
| :--- | :--- | :--- | :--- |
| **1. Capture Engine** | Full screen (multi-monitor), Single window, Custom region, 3s countdown, Pause/Resume/Restart/Cancel, Floating toolbar (excluded from recording), System tray quick launch, Global hotkeys, Recording Presets, Local video import, Mobile USB (Android/iOS). | Native OS engine (`ScreenCaptureKit` on Mac 12.3+, WGC/DXGI on Windows) | FFmpeg 9.0.2 `gfxcapture` (WGC, `capture_cursor=0`, `display_border=0`) with `ddagrab` fallback + `WDA_EXCLUDEFROMCAPTURE` toolbar. Mobile USB deferred to Phase 2. |
| **2. Telemetry & Hooks** | 120Hz mouse `(x, y)` normalized to capture rect, left/right/middle click & drag, cursor icon state (arrow/hand/I-beam/resize), keyboard combos & single keys, typing burst detection, Windows elevated-window tracking. | Native C++ / OS hooks | Dedicated lightweight Win32 helper process: `WH_MOUSE_LL` + `WH_KEYBOARD_LL` paired with 120Hz `GetCursorPos`/`GetCursorInfo` hybrid polling (survives UIPI elevated windows). |
| **3. Physics & Motion** | Newton's 2nd Law spring solver (`Tension`, `Friction`, `Mass`) with 4 presets (`Slow`, `Medium`, `Fast`, `Rapid`) + `Custom` + `Reset` separately for Cursor and Zoom/Pan. Auto-Zoom (`1.0x` to `4.0x`), Manual Zoom, Fixed Zoom Part, 3D Motion (Auto: `Subtle/Default/Strong`; Manual: Tilt presets, X/Y/Z rotation, FOV, X/Y canvas offset `-100%` to `+100%`), 3-channel Motion Blur (Zoom, Screen Move, Cursor Move, default `50`). | GPU shader + spring solver | Deterministic fixed-timestep (240Hz sub-stepped) spring solver in pure TypeScript + WebGL2 3D perspective & directional/radial velocity motion blur shaders. |
| **4. Canvas & Cursor Styling** | Aspect ratios (`Auto`, `16:9`, `9:16`, `1:1`, `4:3`), Crop tool, Padding, Inset, Roundness, Drop Shadow, Solid/Gradient/Wallpaper/Custom backgrounds + Background Blur, Device Frames. Cursor: Show/Hide (global + per-clip), Size, 10+ vector styles, Cursor Angle + Dynamic Direction (velocity tilt), 8+ click animations, click sounds + volume, Hide When Idle (duration + animation), Smooth Path slider, End-of-Video behavior (hold vs return to start). | Compositor layer | Single shared WebGL2 / Canvas2D render graph for both live 60fps preview and frame-exact export. Zero visual mismatch. |
| **5. Camera & Portrait** | 6+ horizontal/vertical presets + Custom freeform drag/resize, Timeline Dynamic Layout Switching (PiP / split / full / hidden), Roundness, Size, Mirror/Flip, Border Frames, Color Filters, Dynamic Scale during zoom, Background Remove/Blur/Replace (no green screen), Portrait Beauty Filter (skin smoothing + brightness). | Local ML + shader | Local MediaPipe/ONNX person segmentation + WebGL2 bilateral skin-smoothing & framing shader. |
| **6. Multi-Track Timeline** | 7 Tracks: Main Video (split, trim, delete, clip speed `0.25x-8x`, per-clip Show Cursor, per-clip Mic/System/Device volume), Zoom/3D Track, Camera Layout Track, Annotations/Masks Track, Subtitles Track, Keyboard Shortcuts Track (individual show/hide), Background Music Track (presets + local import, trim, fade in/out, loop, volume). Snap alignment, hover preview, Undo/Redo. | Track-based NLE UI | Immutable Redux/Zustand EDL state with full Undo/Redo command history and atomic auto-save (`temp` + rename + 5 rolling backups). |
| **7. Annotations & HUD** | Text (basic + styled), Shapes (arrows, lines, rectangles, circles), Masks: Privacy Blur/Mosaic (stackable), Spotlight (dim surround + roundness/opacity), Magnifier lens, Callout (popout + marquee + mask opacity). Keyboard Shortcut HUD (combos or single keys, style, font/bg color, opacity, size, position). | Overlay renderer | Vector + WebGL2 mask pass supporting stacked overlapping regions bound to timeline clips. |
| **8. AI, Audio & Export** | Audio volume up to `300%`, Noise Reduction, Vocal Enhancement, Auto Subtitles (9 local / 55+ cloud in FocuSee) + SRT import/export + block split/merge, Smart Cut (Silence & Filler Word detection, review UI, non-destructive delete, filter, reset), Teleprompter (scroll speed, font, color, transparency), AI Virtual Avatars (cloud). Export: MP4/GIF, `480p` to `4K` + `Original`, `10` to `60 fps`, Quality, GPU acceleration, Copy to Clipboard, Open Folder, Project History, Extract Source Files, Cloud Share Link. | Local + Paid Cloud Credits | **100% Local-First AI:** `faster-whisper` / `whisper.cpp` (99 languages + word timestamps for Smart Cut), FFmpeg `arnndn`/DeepFilterNet noise & voice polish. Hardware FFmpeg export (`NVENC`/`QSV`/`AMF`/`libx264`). AI Avatars & Cloud Hosting kept strictly optional in Phase 2. |

---

## 4. Napkin Math & Local Hardware Verification

### 4.1 Verified Local Machine Reality (Probed Live)
- **OS & CPU:** Windows AMD64, **12 logical cores**
- **Installed & Ready Today:**
  - `Node.js v24.14.0`, `npm`, `pnpm`
  - `FFmpeg 9.0.2-full_build` + `ffprobe` (compiled with **`gfxcapture`** WGC API, **`ddagrab`** DXGI Desktop Duplication, **`arnndn`** RNNoise, **`silencedetect`**, **`libass`** subtitles, and GPU encoders: `h264_nvenc`, `h264_qsv`, `h264_amf`, `h264_mf`, `h264_d3d12va`, `libx264`, `libx265`)
  - `Python 3.14.3` (at `C:\Users\HP\AppData\Local\Python\bin\python.exe`)
  - `Git`, `Flutter`
- **NOT Installed Today:** `rustc` / `cargo`, Visual Studio C++ Build Tools (`cl.exe`), `cmake`, `gcc`, `dotnet`, `adb`.

> [!TIP]
> **Huge Technical Discovery:** FFmpeg 9.0.2 on this machine already ships with Windows native **`gfxcapture`** (`capture_cursor=0`, `display_border=0`, window/monitor/crop capture at 60fps) and **`ddagrab`** (`draw_mouse=0`). That eliminates months of fragile custom C++ DXGI capture code right out of the gate.

### 4.2 Bandwidth, Disk & Memory Napkin Math

| Workload | Exact Formula | Real Number | Engineering Implication |
| :--- | :--- | :--- | :--- |
| **1080p60 Uncompressed RGBA** | `1920 x 1080 x 4 bytes x 60 fps` | **474.6 MB/sec** (8.3 MB/frame) | Never move raw 60fps capture frames across JavaScript IPC. Encode directly in FFmpeg to disk during recording. |
| **4K60 Uncompressed RGBA** | `3840 x 2160 x 4 bytes x 60 fps` | **1,898 MB/sec** (31.6 MB/frame) | GPU texture upload in WebGL2 + hardware H.264/HEVC encoding is mandatory for 4K60. |
| **Live Capture Disk Size (1080p60 @ 16 Mbps)** | `16 Mbps / 8 x 60s` | **120 MB/min** (3.6 GB / 30 min) | Record into crash-safe **Matroska (`.mkv`)** so a crash or power cut never destroys the file (standard `.mp4` loses everything if interrupted before writing the `moov` header). |
| **Live Capture Disk Size (4K60 @ 40 Mbps)** | `40 Mbps / 8 x 60s` | **300 MB/min** (9.0 GB / 30 min) | Check free disk space before starting recording; warn user if `< 5 GB` free and monitor disk space live every 5 seconds. |
| **Telemetry Log (120 Hz)** | `~64 bytes x 120/s x 60s` | **~460 KB/min** (< 15 MB / 30 min) | Trivially fits in memory; stream append as JSONL flushed every 500ms so crashes lose at most 0.5s of cursor log. |
| **Spring Solver Cost (240 Hz)** | 6 floats per sub-step x 240 steps/s | **< 0.1 ms/sec of video** | Pre-compute the entire timeline's smoothed camera + cursor trajectory on every edit in under 5ms! Scrubbing any frame becomes an instant $O(1)$ array lookup. |

---

## 5. Mandatory What-If Risk Handling Matrix

Every major subsystem has a concrete failure mode, detection strategy, and fallback path:

| Subsystem | What If It Fails in Real Life? | Where It Breaks First | How We Detect It (No Silent Failure) | Concrete Fallback / Mitigation |
| :--- | :--- | :--- | :--- | :--- |
| **1. Screen Capture (`gfxcapture`)** | Windows version/GPU driver rejects WGC capture, or target window minimizes/closes mid-recording. | FFmpeg exits with non-zero code or frame output stalls for `> 2s`. | Capture supervisor watches FFmpeg `stderr` frame counter heartbeat every 1s. | Auto-fallback to `ddagrab` (DXGI) -> `gdigrab` (`-draw_mouse 0`). If target window closes, freeze last frame + toast alert instead of crashing. |
| **2. Cursor & Key Hooks** | User clicks an Administrator window (UIPI blocks `WH_MOUSE_LL`), or hook stalls >300ms and Windows unhooks it silently. | Clicks stop generating zoom markers or cursor freezes in preview. | Telemetry helper compares `GetCursorPos` poll against hook timestamps every 250ms; logs mismatch health flag. | Hook runs on dedicated isolated thread (zero work inside callback). Parallel 120Hz `GetCursorPos` + `GetCursorInfo` + `GetAsyncKeyState` fallback keeps cursor moving even over Admin windows. |
| **3. Audio/Video Sync** | VFR screen capture + mic/speaker clock drift + 40 Smart-Cut edits cause voice to drift off lips/clicks. | Audio drifts by 100ms+ after 5 to 15 minutes of recording. | Automated verification test records a visual+audio beep/flash sync pulse at `t=0s`, `t=60s`, `t=300s` and measures ms offset via `ffprobe`/waveform peak check. | Single monotonic `QPC` start clock (`t0`), MKV exact PTS recording, `aresample=async=1:first_pts=0` on audio, and unified EDL exact millisecond-to-sample mapping (never cumulative frame-rounded cuts). |
| **4. GPU Export / Memory** | 4K60 WebCodecs encoder throws hardware error, or GPU VRAM exhausts on a 30-min video, or user cancels mid-export. | Export freezes at 40%, produces green frames, or leaves zombie FFmpeg process eating 4 GB RAM. | Track frame progress, watchdog timeout (15s per frame), VRAM/heap monitor, and `ffprobe` post-export validation (checks duration, video+audio streams, non-zero size). | Automatic fallback from WebCodecs GPU encoder to WebGL2-to-FFmpeg pipe (`NVENC` -> `QSV` -> `AMF` -> `libx264` CPU). Clean `AbortController` + child process tree kill on Cancel. |
| **5. Project Data & Auto-Save** | App crashes or power drops while saving `project.json`. | Corrupted 0-byte `project.json` wipes user's work (FocuSee's worst review complaint). | JSON schema version + checksum validation on load. | Never overwrite `project.json` directly: write `project.json.tmp` -> `fsync` -> atomic rename, plus keep rotating last-5 backups (`backup-1..5.json`). Raw recordings remain untouched. |
| **6. Local AI Models** | User's PC has no NVIDIA GPU or limited RAM when running Whisper or Background Removal. | Transcription crawls or app OOMs. | Hardware probe selects appropriate model tier (`tiny`/`base`/`small` int8 on CPU vs `medium` on GPU) + explicit progress bar with Cancel. | Whisper runs in an isolated worker process (`CPU int8` fallback); webcam segmentation downscales inference mask to `256x144` and upsamples smoothly with edge feathering on GPU. |

---

## 6. Architecture Decision Options (Lock Before Phase 1)

| Criterion | Option A: Electron + React/TS + WebGL2 + FFmpeg 9.0.2 + Small Win32 Hook Helper **(Recommended)** | Option B: Tauri (Rust) + React/TS + WebGL2 |
| :--- | :--- | :--- |
| **Ready on this PC today?** | **Yes.** Node v24, pnpm, FFmpeg 9.0.2 already installed. Zero toolchain blockers. | **No.** Requires installing Rust (`rustup`) + ~5 GB Visual Studio C++ Build Tools first. |
| **Preview = Export Parity** | **100% WYSIWYG.** Same Chromium WebGL2 shader pipeline + WebCodecs GPU encoding + FFmpeg muxing. | WebView2 on Windows has inconsistent WebCodecs/OffscreenCanvas support; often forces maintaining two separate renderers (WebGL preview + Rust `wgpu` export). |
| **Capture & OS Hooks** | FFmpeg `gfxcapture`/`ddagrab` handles 60fps GPU capture; small focused Win32 hook helper handles 120Hz mouse/cursor/keys + `WDA_EXCLUDEFROMCAPTURE`. | Full native Rust crates (`windows-rs`, `cpal`, `rdev`). Cleaner binary, higher upfront C/WinRT debugging time. |
| **Binary Size & RAM** | ~140 MB installer; ~250-400 MB idle RAM (matches FocuSee, Screen Studio, Cursorful). | ~15-25 MB installer; ~80-150 MB idle RAM. |
| **Cross-Platform Path** | Same UI/engine runs on macOS later (swap capture adapter to `ScreenCaptureKit` / `avfoundation`). | Same cross-platform split in Rust backend. |

---

## 7. Gated Step-by-Step Rebuild Roadmap (Zero Skipping, Cross-Check Every Gate)

Every milestone below ends with a **mandatory Verification Gate** (automated tests + visual/audio inspection + checklist sign-off) before the next milestone begins.

- **Stage 0 (Current): Reverse Engineering & Scope Lock**
  - *Deliverable:* This teardown blueprint + locked decisions on stack, product scope, and app name.
  - *Exit Gate:* User confirms Stage 0 choices.
- **Stage 1: Product Design System & Workspace UX (`senior-designer` Phases 1 & 2)**
  - *Deliverable:* Complete design research, aesthetic direction, typography/color/spacing design tokens, screen wireframes (Recorder Bar, Project History, Studio Editor, Export Modal, Teleprompter) with empty/loading/error states.
  - *Exit Gate:* User approves Design Brief and tokens (zero UI code written before approval).
- **Stage 2: Core Foundation & Crash-Safe Project Engine**
  - *Deliverable:* Desktop shell scaffold, atomic project bundle schema (`project.json` + backup rotation + Undo/Redo EDL store), FFmpeg/hardware capability detector, system tray + global shortcuts, `WDA_EXCLUDEFROMCAPTURE` floating windows.
  - *Exit Gate:* Automated tests prove atomic save recovery from simulated crash, schema migration, and hardware encoder detection.
- **Stage 3: Multi-Stream Capture + 120Hz Telemetry Engine (A/V Sync Locked)**
  - *Deliverable:* Full screen / Window / Custom region capture (`gfxcapture` cursor-free + `ddagrab` fallback), Webcam capture, Mic + System Audio loopback, 3s countdown, floating recording bar, 120Hz Win32 mouse/click/cursor-icon/keystroke logger, Teleprompter window.
  - *Exit Gate:* **Sync Torture Test** (5-minute recording with visual/audio markers) verified via `ffprobe` + telemetry alignment within `< 20ms` drift and zero dropped clicks.
- **Stage 4: Physics Engine + Unified WebGL2 Compositor (The Core Magic)**
  - *Deliverable:* Fixed-timestep Spring Physics solver (Tension/Friction/Mass presets), Auto-Zoom generator (clicks + typing bursts), 2D Zoom & 3D Motion perspective engine, 3-channel Motion Blur shader, Canvas styling (aspect ratios, padding, inset, roundness, shadow, wallpapers, background blur), Intelligent Vector Cursor engine (10+ styles, dynamic angle, click animations & sounds, idle hide, end-of-video return).
  - *Exit Gate:* Live 60fps preview benchmark + mathematical unit tests on spring convergence, coordinate transforms across aspect ratios, and cursor click sync.
- **Stage 5: Multi-Track NLE Timeline + Camera Layouts + Annotations Suite**
  - *Deliverable:* 7-track timeline (Video clips with split/trim/speed/per-clip audio & cursor toggle, Zoom/3D track, Camera Layout switching track, Annotations track, Subtitles track, Shortcuts track, Background Music track), 6+ Camera layouts + custom layout drag, Text/Shapes/Privacy Blur/Spotlight/Magnifier/Callout masks, Keyboard Shortcut HUD, Watermark, Custom Presets, Local Video Import.
  - *Exit Gate:* Full editing stress test (50 rapid splits/undos/redos + overlapping masks + layout switches) with zero state corruption and 60fps scrubbing.
- **Stage 6: Deterministic Export Engine + Project History**
  - *Deliverable:* Frame-exact GPU export pipeline (WebCodecs fast path + FFmpeg hardware/CPU fallback) for MP4 (480p to 4K, 10 to 60 fps, quality presets) and 2-pass GIF, live ETA + safe Cancel, Copy to Clipboard, Open Folder, Project History manager (thumbnails, search, batch delete), Extract Source Files.
  - *Exit Gate:* Pixel-parity check (preview frame vs exported MP4 frame SSIM/visual diff), `ffprobe` stream/A-V sync verification, and Cancel memory-leak test.
- **Stage 7: Local-First AI Studio (Zero-Credit Superpowers)**
  - *Deliverable:* Local Whisper transcription (99 languages + SRT import/export + styled caption editor), AI Smart Cut (automatic silence & filler-word detection with review/filter/reset), Local Audio Noise Reduction & Vocal Enhancement, Local Webcam Background Removal/Blur/Replace + Portrait Beauty Filter.
  - *Exit Gate:* Offline end-to-end test (network disabled) proving transcription accuracy, Smart-Cut A/V sync preservation across 20 cuts, and clean webcam mask edges.
- **Stage 8 (Optional Phase 2): Mobile USB Capture, Cloud Sharing & Commercial Layer**
  - *Deliverable (only if selected):* Android/iOS USB screen capture + device frames, AI Virtual Avatars integration, Cloud link sharing with password controls, Licensing/Accounts.
  - *Exit Gate:* End-to-end security, storage, and hardware device test matrix.
