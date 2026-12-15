# L-Guard Hero & Announcement Bar Walkthrough (Figma Replication Pass)

This pass rebuilt the landing hero and top announcement bar on branch `Sprint-6` to match your Figma layout, spacing, clamp-free hardware asset, and Kigali road traffic video while staying clean across mobile, tablet, laptop, and 1920x1080 monitors.

## What Changed

1. **Text-Only Announcement Bar (`UPDATE`):**
   - Updated [public-chrome.css](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/styles/public-chrome.css) to remove the background fill, border, backdrop blur, and drop shadow from `.public-announcement` and `.public-announcement.is-visible`.
   - Kept the 3-zone grid layout (`<` left, `UPDATE` + message center, desktop counter + `>` + `X` right) with 44x44px touch targets and subtle text shadow for legibility over the road footage.

2. **Your Kigali Road & Traffic Background Video:**
   - Optimized `C:\Users\HP\Downloads\HERO L-GUARD\HERO L-GUARD.mp4` (full 51.1s preserved, audio track stripped, 1280x720 H.264 High profile, `+faststart`) from **63.67 MB** down to **7.57 MB** at [rwanda-hero-loop.mp4](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/public/videos/rwanda-hero-loop.mp4).
   - Generated matching first-frame poster variants (`rwanda-hero-poster.jpg` and `768w`/`1200w`/`1920w` WebP) so initial paint transitions cleanly into video playback with no cut jump.
   - Updated metadata comment in [landing.constants.ts](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/landing/landing.constants.ts).

3. **Trimmed Clamp-Free Hardware Render & Precision Callout Lines:**
   - Trimmed 1,050px of invisible horizontal transparent padding from your uploaded PNG (`2000x788` -> `994x758` with balanced edge clearance) and exported fresh [product-figma.png](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/public/images/story/hero/product-figma.png), `product-figma.webp`, and `480w`/`768w`/`850w`/`1200w` WebP variants.
   - Rebuilt [line-accident.svg](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/public/images/story/hero/line-accident.svg), [line-data.svg](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/public/images/story/hero/line-data.svg), and [line-response.svg](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/public/images/story/hero/line-response.svg) to match the crisp two-segment angled Figma leader lines (`#2D5BFF`, uniform stroke and circular end dots).

4. **Figma Edge-to-Edge Scaling, Alignment & Deeper Dark Overlay:**
   - Expanded container width from `1650px` to `2480px` with tight `~2.6vw` side gutters in [public-chrome.css](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/styles/public-chrome.css) and [landing-hero.css](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/styles/landing-hero.css) so wide desktop screens (`1920px` and `2400px`/80% zoom) fill ~95% of the viewport width with zero wasted side margins.
   - Updated [HeroSection.tsx](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/landing/components/HeroSection.tsx) and [landing-hero.css](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/styles/landing-hero.css):
     - Full-viewport hero height (`min-height: 100svh`) so the white `About L-Guard` section never peeks into first paint on wide monitors.
     - Single semantic `<h1>` displaying `Because   a` (flush-spaced on desktop, naturally centered on tablet/mobile), `minute can`, and `SAVE A LIFE` (`#2463EB`) in bold Poppins 800, scaling smoothly up to `7.8rem` alongside a `clamp(260px, 21vw, 380px)` frosted dark-glass `GET STARTED` button and up to `1380px` clamp-free device container.
     - Deepened the background scrim (video/poster `brightness(0.56)` + layered midnight-navy directional veil + subtle royal-blue top tint and hardware halo) so bright street signs in the footage stay subdued while white text, `#2463EB` accents, and callout lines pop cleanly.
     - Clean responsive tablet/mobile stack with icon feature chips and the scroll-revealed compact `Live Demo` pill.

5. **Formula-1 Racing Border Beam, Real Live Demo Preview & Mobile Declutter:**
   - Added a GPU-composited `@property` rotating `conic-gradient` perimeter beam (`1.75px` bright icy-white-to-blue leading edge + directional outer glow) around `.hero-start` (`GET STARTED`) in [landing-hero.css](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/styles/landing-hero.css), paused cleanly under `prefers-reduced-motion`.
   - Replaced the external Mixkit URL and dark AI crash poster in [FloatingVideoCTA.tsx](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/landing/components/FloatingVideoCTA.tsx) with a self-hosted 7.5s 9:16 Kigali motorcycle traffic clip ([live-demo-preview.mp4](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/public/videos/live-demo-preview.mp4), 631 KB) and matching poster ([live-demo-poster.jpg](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/public/images/story/hero/live-demo-poster.jpg)), wired via two constants (`LIVE_DEMO_VIDEO` / `LIVE_DEMO_POSTER`) for a 1-file drop-in when your edited video arrives.
   - Switched every pulsing red indicator dot (`bg-red-500`) across `pill`, `peek`, and `expanded` states to L-Guard electric blue (`#3B82F6` / `#60A5FA`).
   - Decluttered mobile hero (`< 768px`): kept `FloatingVideoCTA` hidden at the top of the hero until scroll reveal, replaced the 3 bordered feature pills with a clean borderless electric-blue dot spec line, and added concise single-line mobile update strings (`PUBLIC_ANNOUNCEMENTS_MOBILE`) in [public-nav.ts](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/public-site/constants/public-nav.ts) and [PublicTaskbar.tsx](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/public-site/components/PublicTaskbar.tsx) so `375px` phones show zero `...` cutoff.

6. **Dual-Mode X-Ray (Hover Loupe + Box-Free Physical Slide Switch) & Hover-Revealed Feature Callouts (Hero Only):**
   - Removed the separate `Inspect inside` button, the helper text below the device, and any internal material or component labels. Only `GET STARTED` sits in the left CTA row.
   - Restored the smooth cursor-tracking circular X-ray hover lens in [HeroSection.tsx](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/landing/components/HeroSection.tsx) and [landing-hero.css](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/styles/landing-hero.css), using pixel-exact radius math (`--xray-r` in `px`) so the thin circular optical ring aligns flush with the X-ray clip edge and runs an on-demand `requestAnimationFrame` loop (zero idle CPU).
   - Kept the invisible clickable hit zone over the physical white side slide switch (`37.8%, 66.1%`, rotated `29deg`) flanked by crisp white directional arrows (`<-` and `->`), with the glowing rectangle box completely removed (`border: 0; background: transparent; box-shadow: none;` at rest, hover, and active states). Clicking or tapping the switch locks full X-ray ON across the whole device; clicking again unlocks back to hover-lens mode (or solid shell on mobile).
   - Updated the 3 desktop callout lines (`Accident Detection`, `Data Analytics`, `Emergency Response`) so they rest as subtle blue anchor dots on the hardware and smoothly reveal on hover or while full X-ray is active.
   - Left every other landing section untouched.

7. **Minimal Mobile Hero & Auto-Expiring Luxury Winter Decor:**
   - Removed the 3-dot feature row (`hero-feature-chips`) on mobile and reordered the stacked mobile Hero in [HeroSection.tsx](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/landing/components/HeroSection.tsx) and [landing-hero.css](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/styles/landing-hero.css) so the bold slogan (`Because a / minute can / SAVE A LIFE`) leads at a larger size (`39.75px` on `375px`), followed by a balanced 2-line subtitle (`"Real-time crash alerts and emergency response."`), the unobstructed L-Guard hardware, and the full-size `GET STARTED` CTA sitting cleanly in the bottom thumb zone (replacing the 3-dots). Desktop keeps the exact two-column Figma alignment.
   - Added an auto-expiring seasonal gate (`Dec 1 to Jan 5`, overrideable in one line) in [seasonal.ts](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/config/seasonal.ts).
   - Added a lightweight non-interactive `<canvas>` snowfall layer ([SeasonalSnowCanvas.tsx](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/components/SeasonalSnowCanvas.tsx): 24-30 soft tiny flakes on desktop, 10 on mobile, auto-pauses when tab is hidden or under `prefers-reduced-motion`) and a thin draped desktop navbar wire with 20 warm-champagne-gold and icy-white micro-twinkle lights ([WinterNavbarGarland.tsx](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/components/WinterNavbarGarland.tsx)), wired via [PublicTaskbar.tsx](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/public-site/components/PublicTaskbar.tsx) and [public-chrome.css](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/shared/styles/public-chrome.css).

## Visual Verification

````carousel
![Desktop 1920x1080 hero with Luxury Winter navbar micro-lights and sparse falling snow](C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/winter-desktop-1920.png)
<!-- slide -->
![Desktop 1920x1080 hero on hover showing circular X-ray loupe plus the 3 approved feature callouts under snowfall](C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/winter-desktop-1920-hover.png)
<!-- slide -->
![Desktop 1920x1080 hero after clicking the box-free physical side switch to lock full X-ray ON](C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/hero-1920-xray.png)
<!-- slide -->
![Minimal mobile 375x812 hero with bold slogan, 2-line subtitle, unobstructed hardware, and bottom thumb-zone CTA](C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/winter-mobile-375.png)
<!-- slide -->
![Minimal mobile 375x812 hero after tapping the box-free physical side switch to open full X-ray](C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/winter-mobile-375-xray.png)
````

## Checks Passed

- `npm run build` (`tsc && vite build`): exited 0 cleanly in 36.26s (`LandingPage` chunk `9.97 kB` gzip).
- Live Playwright verification against `http://localhost:5173` (`React.StrictMode` active) across `1920x1080` (rest + hover X-ray), `1440x900`, `375x812` (minimal rest + tap X-ray), and `320x568`:
  - `failedAssets`: `0`, `consoleErrors`: `0`, `overflowX`: `false` on every viewport (including `320px`).
  - `desktop1920`: `garlandVisible: true`, `bulbCount: 20`, `snowPointerEvents: "none"`, hover X-ray loupe `174.6px` works without interference.
  - `mobile375`: `garlandVisible: false`, `chipsCount: 0`, `mobileDescVisible: true` (2 balanced lines, `44px` tall), `headlineFontSize: 39.75px`, CTA `bottom: 646px` (fits cleanly above `812px` fold in the thumb zone), tap X-ray opens cleanly (`414.1px`).
- Zero em-dashes verified across all modified files.
