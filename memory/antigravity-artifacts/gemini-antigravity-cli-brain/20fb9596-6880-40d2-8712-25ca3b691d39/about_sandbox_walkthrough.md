# Sandbox Draft: Exact Main Home Page About Replica (Figma Spacing & Bug Fixes)

Preview live at `http://localhost:5173/testing-home-page` (below the synced approved Hero). Zero live `/` main files were modified.

## Exact Fixes Applied to the Main Home Page Replica
1. **Swapped mismatched `ffff.png` (`5487x5343`, 3.94 MB) back to original Figma `road-path.png` (`1024x795`, 143 KB)** and derived `EXACT_ROAD_PATH_D` analytically from `road-path.png`'s exact `y=25`, `R=124` arcs, and `y=769` centerline. The yellow trail, original blue car, upright wreck + smoke, and responding ambulance now ride dead-on the white dashed centerline with zero drift.
2. **Removed the two broken decorative image icons (`deco-bl.png` and `deco-tr.png`),** which contained raw SVG text saved with a `.png` extension, and kept the original Figma `Group 30.svg` pattern cleanly behind the stage.
3. **Matched Figma Frame 77 (`frame-77-reference.png`, `1024x963`) spacing:**
   - Locked `.sr-road-stage` to `max-width: 1440px` (`aspect-ratio: 1024 / 963`) with pixel-matched (`#17178D`) edge-to-edge road extensions on wide screens so `About L-Guard`, the sign, the road curves, and `The Problem` never stretch apart into empty white canyons.
   - Positioned `About L-Guard` (`left: 4.3%, top: 14.5%`) and `The Problem` (`left: 55%, top: 54.5%`) with crisp visible bullets (`list-style: disc`), matching the Figma copy and original `sign-post.png` highway gantry sign (`z-index: 2` board cleanly over `z-index: 1` posts).
- **Files:** [AboutRoadSandboxSection.tsx](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/testing-home/components/AboutRoadSandboxSection.tsx), [about-road-sandbox.css](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/testing-home/components/about-road-sandbox.css).

## Visual Verification

````carousel
![Desktop 1920x1080 exact Figma replica with car and yellow trail centered on road-path.png](C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/about-figma-1920.png)
<!-- slide -->
![Desktop 1920x1080 scrolled state with upright wreck and ambulance centered on bottom road](C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/about-figma-1440.png)
<!-- slide -->
![Mobile 375x812 clean stacked About L-Guard, road animation, and bulleted The Problem](C:/Users/HP/.gemini/antigravity-cli/brain/20fb9596-6880-40d2-8712-25ca3b691d39/about-figma-375.png)
````

## Checks Passed
- Live Playwright check on `http://localhost:5173/testing-home-page`: `0` broken images, `0` horizontal overflow on `1920px`, `1440px`, and `375px`, zero off-road drift.
- `npm run build` (`tsc && vite build`): exited 0 cleanly in `28.26s`.
