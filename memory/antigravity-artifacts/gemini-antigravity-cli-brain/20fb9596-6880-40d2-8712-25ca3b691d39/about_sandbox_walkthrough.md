# Lightweight 4-Shot Kigali Moto Scroll Cinema Walkthrough (`/testing-home-page`)

This sandbox draft replaces the grainy 60-frame car GIF sequence (`4.21 MB` download, `~295 MB` decoded browser RAM) with a custom 4-shot native 16:9 (`1344x756`) **Kigali motorcycle white-clay GPU camera-dolly sequence** (`443.9 KB` total, `~16 MB` decoded RAM). Zero live `/` main landing files were modified.

## Performance & Crash-Prevention Engineering

| Metric | Previous 60-Frame Car GIF | New 4-Shot Kigali Moto Cinema |
|---|---|---|
| **Visual Source** | `800x600` 256-color dithered GIF upscaled | 4 native `1344x756` (16:9) white-clay studio 3D renders |
| **Network Weight** | `4.21 MB` (60 WebP requests) | **`443.9 KB` total** (4 WebP requests, 90% reduction) |
| **Decoded Browser RAM** | `~295 MB` (mobile tab crash risk) | **`~16 MB` RAM** (95% reduction) |
| **Render Path** | `<canvas>` `drawImage()` every scroll tick | **Zero `<canvas>`**: GPU-composited `scale3d` + `opacity` only |
| **Idle & Off-Screen Hygiene** | Eager 60-frame preload + permanent layers | `IntersectionObserver` lazy preload (`220px` margin) + automatic `will-change` release (`40px` margin) + `visibility: hidden` culling |
| **Dead Asset Cleanup** | `about-city/` 60 car frames shipped in `dist/` | Removed dead car sequence folder cleanly |

## Interactive Kigali Moto Story

1. **Shot 01 (`shot-01-aerial.webp`, `180 KB`):** High-altitude sunlit white-clay Kigali featuring the **Kigali Convention Centre dome**, Kimihurura Roundabout, terraced Kigali hills, and boulevard motos (`01 / About L-Guard`).
2. **Shot 02 (`shot-02-descent.webp`, `107 KB`):** Mid-altitude forward swoop down that exact tree-lined avenue behind cruising white-clay motos heading toward the dome.
3. **Shot 03 (`shot-03-moto-chase.webp`, `85 KB`):** Low street-level chase right behind a Kigali commuter motorcycle with a wide sunlit left lane holding `02 / The Problem`.
4. **Shot 04 (`shot-04-moto-cockpit.webp`, `73 KB`):** First-person motorcycle handlebar cockpit looking down the Kigali boulevard with pixel-locked interactive controls inside [AboutRoadSandboxSection.tsx](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/testing-home/components/AboutRoadSandboxSection.tsx) and [about-road-sandbox.css](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/testing-home/components/about-road-sandbox.css):
   - **Real L-Guard Unit (Center Handlebar Bridge):** Directly clickable primary CTA (`/about`), clean at rest (no wireframe box) with a pulsing blue beacon synced to the top-right hardware button and a floating `Learn our mission ->` tag. Hovering lights the perimeter halo and highlights the 3 live capability signals.
   - **Blank Circular Speedometer Pod (Left Handlebar):** Houses a tactile `How it works` circular cockpit button that glides smoothly to `#services`.
   - **Mobile Portrait (`375x812`):** Native sticky `100svh` runway keeps the physical L-Guard device centered and directly tappable while copy and controls clear both the top navbar and the expanded mobile `Live Demo` bar.

## Verified Visual Captures (Live Vite Dev Server with React StrictMode)

````carousel
![Beat 01 - Overhead white-clay Kigali with Convention Centre dome at 1920x1080](/C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/moto-1920-beat1-aerial.png)
<!-- slide -->
![Transition Shot 02 - Mid-altitude Kigali boulevard descent toward Kimihurura Roundabout and motos](/C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/moto-1920-shot2-descent.png)
<!-- slide -->
![Beat 02 - Low street-level Kigali motorcycle chase with Problem copy in the open left lane](/C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/moto-1920-beat2-chase.png)
<!-- slide -->
![Beat 03 - First-person Kigali moto cockpit resting state with real L-Guard hardware and speedometer CTA](/C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/moto-1920-beat3-cockpit.png)
<!-- slide -->
![Beat 03 Hover - Hovering the physical L-Guard hardware lights the blue halo and illuminates the 3 capability signals](/C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/moto-1920-beat3-hover.png)
<!-- slide -->
![Beat 03 Laptop 1440x900 - Cockpit text and controls stay fully clear of the expanded Live Demo card](/C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/moto-1440-beat3.png)
<!-- slide -->
![Beat 03 Mobile 375x812 - Centered tappable L-Guard unit with clear top copy and bottom button above Live Demo bar](/C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/moto-375-beat3.png)
````

## Live Verification Summary

- **Payload & DOM:** `443.9 KB` total across all 4 WebPs, `0` `<canvas>` elements, `0` broken images, `0` failed requests, `overflowX: false` across `1920x1080`, `1440x900`, and `375x812`.
- **Interactions:** Clicking the physical L-Guard device navigated directly to `/about` on desktop and mobile; hovering activated `.is-highlighted`; clicking the circular speedometer pod scrolled `+1314px` smoothly to `#services` (`20px` from top).
