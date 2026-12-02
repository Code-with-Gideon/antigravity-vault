# L-Guard Launch Ad Video Animation - Implementation Plan

## Goal Description

Build a broadcast-clean, ad-ready **Launch Video Animation** for **L-Guard** following the **Problem -> Solution -> Demo -> CTA** narrative arc (`38-42 seconds` runtime), engineered specifically to run on paid social and B2B ad channels (Instagram Reels, TikTok, Meta Ads, WhatsApp Status, LinkedIn, YouTube, and `www.lguard.tech`).

Instead of relying on AI video generators (which warp logos, misspell `"L-Guard"`, and hallucinate fake hardware), this plan uses a **deterministic local Motion-Graphics Studio Engine** (**HTML5 + SVG + GSAP Timeline**, stepped frame-by-frame in **Playwright Chromium** and encoded with **FFmpeg 9.0.2**). This gives us pixel-accurate official brand typography, real L-Guard hardware imagery, optional real Kigali demo footage from KoraRide and Urumuri, and a single JSON script config so we can swap hooks, audiences (B2C vs. B2B), or languages (English / Kinyarwanda) and re-render fresh ad variants in ~60 seconds.

---

## User Review Required

> [!IMPORTANT]
> **Strict Advisor Reality Check on Paid Ad Videos (What-If Risk Analysis):**
> Think of a paid social ad like handing a flyer to someone running to catch a bus. If the first 3 seconds waste time on a slow fading logo, 75%+ of viewers scroll away and ad costs spike.
>
> - **Risk 1 (Silent Autoplay Failure):** Over half of mobile ad views start muted. If the story relies only on voiceover, it fails silently. **Mitigation:** Every key beat uses large, high-contrast kinetic captions inside platform safe zones so the ad hits just as hard muted as with sound on.
> - **Risk 2 (Wrong CTA / Funnel Friction):** Because L-Guard customers order hardware first (and devices arrive pre-linked to their account), an ad saying *"Download the App"* creates dead clicks and confusion. **Mitigation:** CTA must route straight to **Order / Request Demo** (`www.lguard.tech` or WhatsApp `+250 796 591 636`).
> - **Risk 3 (Robotic Voiceover Credibility Drop):** Generic synthetic TTS can make a serious road-safety hardware brand feel cheap on Kigali paid ads. **Mitigation:** Produce clean studio SFX + modern ambient music + burnt-in kinetic captions as the default master, plus a clean voice-ready track so Eve can record a real human voiceover (English or Kinyarwanda) in CapCut without rebuilding the animation.
> - **Risk 4 (Single Aspect Ratio Waste):** A 16:9 landscape video looks tiny on Reels/TikTok; a 9:16 vertical video wastes LinkedIn/web space. **Mitigation:** Render both **9:16 Vertical (`1080 x 1920`)** and **16:9 Widescreen (`1920 x 1080`)** natively from the same GSAP timeline using responsive layout presets.
> - **Risk 5 (Unverified Claims / Ad Rejection):** Meta and LinkedIn flag unsupported medical or numeric claims (e.g. *"99% survival rate"* or *"trusted by thousands"*). **Mitigation:** Keep all claims 100% factual (automatic impact detection, live GPS + offline GSM alerting, tamper-resistant mount, pre-linked delivery). Zero `"V7"` mentions, zero uncertified CE/RoHS badges.

---

## Open Questions

> [!WARNING]
> Please confirm these 4 choices before execution starts so we lock the exact script, visual mode, and CTA on the first render:
>
> 1. **Primary Ad Audience (Who pays for this first campaign?):**
>    - **Option A (Recommended):** Build **1 core animation with 2 swap-in hook/CTA cuts** (Cut 1 for **Individual Riders / Bike Owners**, Cut 2 for **Fleet Operators & Cooperatives** like KoraRide/Urumuri).
>    - **Option B:** Individual Moto Riders (B2C) only.
>    - **Option C:** Fleet Operators & B2B Partners only.
> 2. **Demo Act Visual Style (`0:18 - 0:32`):**
>    - **Option A (Recommended - Hybrid):** Clean Apple-style vector/UI motion graphics **plus** 4-6 seconds of trimmed, color-matched **real Kigali electric moto footage** from our KoraRide/Urumuri demo folders so buyers see the real hardware mounted on a real bike.
>    - **Option B (100% Pure Animation):** Pure clean vector + studio hardware cutout animation from start to finish (zero live video clips).
> 3. **Audio & Voiceover Mode:**
>    - **Option A (Recommended):** Modern electronic pulse soundtrack + crisp synthesized UI/impact sound effects + bold kinetic typography (**no AI voiceover**), plus a CapCut-ready clean master so Eve or Gideon can drop a natural human voiceover later.
>    - **Option B:** Add a clean neural English voiceover track right now alongside the music/SFX version.
> 4. **Primary Ad Call-to-Action (CTA):**
>    - Which exact destination should the end-card push: **`Order Now at www.lguard.tech`**, **`WhatsApp +250 796 591 636 to Order / Book Demo`**, or **both**? (And confirm whether pricing stays off the ad.)

---

## Creative Architecture & Storyboard (38-42 Seconds)

### Visual & Brand System (`/brand` + `/design`)
- **Color Palette (Matching Your Clean White Flagship Identity + Emotional Contrast):**
  - **Act 1 (Problem - High Tension):** Midnight Slate `#0B1120`, Emergency Crimson `#EF4444` (radar impact ripple & ticking timer), Crisp White `#FFFFFF`.
  - **Act 2 & 3 (Solution & Demo - Calm Clarity):** Pure Matte White `#FFFFFF`, Pale Ice Geometric Labyrinth `#E8EEF8` (official SVG), Deep Royal Blue `#02298E`, Cobalt Accent `#2563EB`.
  - **Act 4 (CTA - Executive Authority):** Deep Royal Blue `#02298E` + subtle tone-on-tone labyrinth + Pure White `#FFFFFF` typography & white-outlined `L-Guard` logo.
- **Typography:** `Montserrat` (ExtraBold/Black headlines, SemiBold body, tabular numerals for live crash-response stopwatch and GPS coordinates) aligned with your packaging, entrance, and merch identity.
- **Safe Zones (9:16 Reels/TikTok):** Top `220 px`, Bottom `380 px`, Right `140 px` kept clear of critical text and CTA buttons so platform UI overlays never block headlines.

### Narrative Flow & Timing Diagram

```mermaid
flowchart LR
    A["0:00-0:08 PROBLEM\nDark Kigali Road + Impact\nStopwatch Ticking Up"] --> B["0:08-0:18 SOLUTION\nWhite Wipe + Real Hardware\n3 Animated Sensor Callouts"]
    B --> C["0:18-0:32 DEMO\nMount -> Auto-Alert Map\nHospital + Fleet + Family"]
    C --> D["0:32-0:40 CTA\nRoyal Blue Brand Lockup\nOrder / Demo + QR / URL"]
```

### Beat-by-Beat Motion Breakdown

| Beat & Time | Visual Motion & Assets | On-Screen Kinetic Copy | Sound Design Cue |
| :--- | :--- | :--- | :--- |
| **1. Problem Hook** (`0:00 - 0:08`) | Instant start (zero logo intro). Dark vector road map of Kigali with a glowing bike beacon moving fast -> sudden red shockwave ring (`IMPACT`) -> spinning red stopwatch ticks rapidly (`00:01 -> 04:18`). | **"A rider crashes alone."** -> **"No call. No location. Minutes lost."** -> **"Every minute decides survival."** | Low tension pulse, sharp impact thud at `0:02.5`, crisp rhythmic stopwatch ticks. |
| **2. Solution Reveal** (`0:08 - 0:18`) | High-velocity Royal Blue diagonal wipe clears the darkness into crisp Pure White + subtle pale `#E8EEF8` labyrinth. Real `L-Guard` hardware cutout (`device_solo.png`) enters with smooth 3D tilt and subtle specular sheen. Three animated callout pins expand cleanly from the device. | **"Meet L-Guard."** -> **"The smart black box for African roads."** -> Callouts: `Auto Crash Detection` / `Live GPS + Offline GSM` / `Tamper-Resistant Mount` | Uplifting clean sweep whoosh, modern ambient synth groove kicks in, 3 crisp UI pop clicks. |
| **3. Live Demo** (`0:18 - 0:32`) | **Part A (`0:18-0:23`):** Handlebar split clamp (`clamp_solo.png`) locks onto bar (+ optional 4s trimmed real KoraRide/Urumuri bike mount clip framed cleanly inside a rounded card). **Part B (`0:23-0:29`):** Live animated Kigali GPS map drops a blue pin and pulses beams out to 3 crisp UI alert cards (`Nearest Hospital / Responders`, `Fleet Dashboard`, `Emergency Contact`). **Part C (`0:29-0:32`):** Clean white packaging box flash (`Pre-linked out of the box`). | **"1. Clamp & Ride"** -> **"2. Crash Detected -> GPS Alert Sent in Seconds"** -> **"3. Pre-Linked to Your Account. Ready Out of the Box."** | Mechanical lock click, bright radar ping, triple notification chime. |
| **4. CTA End-Card** (`0:32 - 0:40`) | Smooth Royal Blue `#02298E` wipe with subtle labyrinth. Official white-outlined `L-Guard` logo locks centered with breathing glow, tagline resolves cleanly, pulsing CTA pill animates in with website, WhatsApp, and QR code (on 16:9). | **`L-Guard`** / **"Because a minute can save a life."** / CTA Button: **`Order Now / Book a Demo`** / **`www.lguard.tech` \| `+250 796 591 636`** | Warm musical swell + clean final brand chime (2s clean hold at end for ad clicks). |

---

## Proposed Changes

All workspace generation scripts and intermediate frame pipes will live cleanly under `scratch/launch_video/`, and final ad-ready `.mp4` videos + CapCut project kit will export cleanly to `C:\Users\HP\Downloads\LGuard_Launch_Video_Ad_Pack\`.

---

### 1. Motion-Graphics Engine & Local Dependencies

#### [NEW] `scratch/launch_video/package.json`
- Minimal isolated Node project inside `scratch/launch_video/` installing `playwright` (reusing the already-installed local `chromium-1234` binary in `C:\Users\HP\AppData\Local\ms-playwright` so zero browser download is needed) and `gsap` (local bundled GSAP 3.12 so rendering works 100% offline with zero CDN hiccups).

#### [NEW] `scratch/launch_video/ad_config.json`
- Single clean JSON configuration holding all editable copy, timings, audience presets (`b2c_rider`, `b2b_fleet`), CTA text, brand color tokens (`#02298E`, `#2563EB`, `#FFFFFF`, `#E8EEF8`, `#0B1120`, `#EF4444`), and optional live demo clip paths. Enables 60-second A/B hook re-renders later.

---

### 2. Responsive GSAP Animation Scene (`9:16` + `16:9`)

#### [NEW] `scratch/launch_video/scene.html`
- Self-contained HTML5 + SVG + GSAP Timeline animation canvas supporting `?format=9x16&variant=b2c` and `?format=16x9&variant=b2b` URL parameters.
- Exposes a deterministic `window.seekFrame(frameIndex, fps)` API that scrubs `masterTimeline.time(frameIndex / fps)` cleanly with zero `requestAnimationFrame` drift or dropped frames.
- Embeds official local brand assets (`lguard_logo_full.png`, `lguard_logo_outlined.png`, `device_solo.png`, `clamp_solo.png`, `pattern_clean_ice.svg`, `pattern_door_blue.svg`, `qr_lguard.png`).

---

### 3. Deterministic Frame-Accurate Renderer & Audio Synthesizer

#### [NEW] `scratch/launch_video/render_video.mjs`
- Launches Playwright headless Chromium pointing at `scene.html` at exact `1080 x 1920` (9:16) or `1920 x 1080` (16:9).
- Steps frame `0` through `1200` (`40s @ 30fps`), streaming lossless PNG buffers over `stdin` directly into `ffmpeg.exe` (`-f image2pipe -vcodec png -framerate 30 -i - -c:v libx264 -pix_fmt yuv420p -crf 17 -preset slow`).
- If Hybrid Mode is selected, trims and crops 1-2 sharpest KoraRide/Urumuri demo clips via `ffmpeg` and composites them seamlessly into the Demo beat video frame window.

#### [NEW] `scratch/launch_video/synth_audio.py`
- Builds a clean, studio-balanced stereo soundtrack (`48 kHz WAV -> AAC 192 kbps`) synchronized to exact timeline timestamps:
  - Subtle dark pulse + impact thud + ticking stopwatch (`0:00 - 0:08`),
  - Clean transition whoosh + warm uplifting modern tech synth bed (`0:08 - 0:40`),
  - Precision UI clicks, clamp lock sound, radar ping, triple alert chime, and clean CTA resolve.
- Muxes audio cleanly into final MP4 masters AND outputs a **voiceover-ducked CapCut-ready version** (`-6 dB` music bed + separate `.srt` caption file) so Eve can add human voiceover effortlessly.

---

### 4. Final Ad Deliverables (Exported to Downloads)

#### [NEW] `C:\Users\HP\Downloads\LGuard_Launch_Video_Ad_Pack\`
1. `01_LGuard_Launch_Ad_9x16_Reels_TikTok.mp4` (`1080 x 1920`, H.264/AAC, ready for Instagram Reels, TikTok, Meta Stories, WhatsApp Status)
2. `02_LGuard_Launch_Ad_16x9_LinkedIn_Web.mp4` (`1920 x 1080`, H.264/AAC, ready for LinkedIn Ads, YouTube, website hero, pitch decks)
3. *(If dual-audience approved)* `01B_..._B2B_Fleet.mp4` & `02B_..._B2B_Fleet.mp4`
4. `CapCut_Human_Voiceover_Kit/` (Voice-ready clean master + `.srt` subtitle file + 40-second timed voiceover script for Eve)
5. `LGuard_Launch_Video_Ad_Pack.zip` (1-click archive)

---

## Verification Plan

### Automated Tests
1. **Media Stream & Ad-Spec Validation (`ffprobe`):**
   - Run `ffprobe -v error -show_format -show_streams <output.mp4>` on every exported MP4 to confirm:
     - Exact resolutions (`1080x1920` and `1920x1080`),
     - Exact frame rate (`30.000 fps`),
     - Universal social-ad compatibility (`h264`, `yuv420p`, `aac` `48000 Hz` stereo, `-movflags +faststart`),
     - Target runtime (`38-42s`) and clean file size (`< 25 MB` for instant WhatsApp & ad-manager uploads).
2. **Audio Loudness Verification (`ffmpeg loudnorm`):**
   - Verify integrated loudness sits cleanly around `-14 LUFS` (standard Reels/TikTok/YouTube target) with zero digital clipping (`true peak <= -1.0 dBTP`).

### Manual Visual Verification
1. **12-Keyframe Storyboard Strip Inspection:**
   - Extract 12 evenly spaced keyframes across all 4 acts (`0:01`, `0:03`, `0:06`, `0:09`, `0:12`, `0:15`, `0:19`, `0:23`, `0:26`, `0:30`, `0:34`, `0:38`) from BOTH the `9:16` and `16:9` MP4 renders into lightweight `<220 KB` contact sheets and visually inspect every beat for:
     - Zero text clipping or safe-zone overlap (checking Reels/TikTok UI overlay guides),
     - Exact `"L-Guard"` spelling and official brand colors (`#02298E`, `#FFFFFF`, `#E8EEF8`),
     - Clean contrast, zero awkward mid-transition frames, and readable CTA/QR end-cards.
2. **Playback Check by User:**
   - Gideon plays both final MP4s locally (muted first, then with sound) to verify emotional pacing before uploading to Meta/TikTok/LinkedIn Ads or handing the Voiceover Kit to Eve.
