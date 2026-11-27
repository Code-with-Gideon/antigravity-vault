# WAG MULTIVERSE — Portfolio v2 for Erioluwa Olowoyo

## Context

Erioluwa wants to replace his outdated Webflow portfolio (https://erioluwa-olowoyo-portfolio.webflow.io/) with a modern, awwwards-tier site that reflects his identity as a **W**eb / **A**pp / **G**ame designer-developer. The new site will be built fresh on his desktop, deployed manually by him later. He has greenlit the **Parallel Universes** direction with hints toward Bruno Simon–style playfulness, asked to avoid heavy gradients, and wants something production-ready quickly.

The trilogy in his self-description (WAG) is the spine of the whole site: **three parallel universes** (Web, App, Game) the visitor traverses via scroll, each its own visual world, unified by a recurring "OLOWOYO ERIOLUWA" wordmark. No vague "designer/developer" mash; instead three named, walkable identities that resolve into one at the end.

Outcome: a deployable Next.js + R3F site at `C:\Users\HP\Desktop\portfolio` that he can push to Vercel under his own domain, with project content authored as MDX so he can edit case studies without touching the React.

## Concept lock — "WAG Multiverse"

**Narrative arc:** 0) Loader assembles W → A → G letters. 1) Hub presents three portals. 2) Visitor traverses Web → wormhole → App → wormhole → Game. 3) Convergence collapses the three back into one wordmark for testimonials + contact.

**Visual principles (per Erioluwa's note: avoid gradient soup):**
- Hard color zones, not blended gradients. Each universe owns one accent color.
- Grain/noise overlay site-wide for paper-like depth.
- Strong variable typography (display italic + clean sans).
- Real motion (GSAP scroll-driven + R3F) over CSS pseudo-3D.
- Restrained palette: deep ink `#0A0908`, bone `#F2F0E6`, per-universe accent.

**Per-universe direction:**
| Universe | Accent | Vibe | Hero interaction |
|---|---|---|---|
| **W** Web | Electric coral `#FF4D4D` | Blueprint grid, terminal/code feel, sharp edges | Project cards reveal on scroll with line-draw entrance |
| **A** App | Mint `#7FE7C4` | Glass + device frames, soft shadows but flat | Floating phone you drag-spin in 3D; scroll syncs the in-phone UI |
| **G** Game | Violet `#A78BFA` | Deep space, particles, DOF | Playable Astro-Drift mini-game tied to ASTRO-EDU |

**Transitions:** Wormhole shader (R3F + custom GLSL) tunnels camera between universes during scroll. Letters morph W→A→G in the corner during transit.

## Tech stack

- **Next.js 15** (App Router) + **TypeScript** (strict)
- **React Three Fiber** + **drei** + **postprocessing**
- **GSAP** + **ScrollTrigger** + **Lenis** (smooth scroll)
- **Framer Motion** (UI microinteractions)
- **Tailwind v4** + CSS variables for theme zones
- **@react-three/rapier** (Astro-Drift physics)
- **next-mdx-remote** (project content as MDX)
- **Troika text** (3D type for letter morphs)
- Fonts: **PP Neue Montreal** (body) + **Migra Italic** (display); Inter + EB Garamond Italic as free fallbacks
- Icons: **Lucide**
- Deploy target: Vercel (Erioluwa handles domain)

## Sections / sitemap

1. **PRELUDE** — single dot becomes W, then A, then G; locks into "WAG" wordmark; then "OLOWOYO ERIOLUWA — Designer × Developer × Maker".
2. **HUB** — three portals (W/A/G) on a single screen; about blurb; scroll arrow.
3. **W · WEB UNIVERSE** — vertical scroll with 5 project cards:
   - Nomba product design (case study)
   - Save the Nature *(Figma — user to supply URL)*
   - Nike Landing Page *(Figma — user to supply URL)*
   - Alarm Neomorphism *(Figma — user to supply URL)*
   - Real Estate *(Figma — user to supply URL)*
4. **WORMHOLE 1** (W → A).
5. **A · APP UNIVERSE** — phone-scene + cards:
   - KNEASY *(needs screenshots + 1-paragraph story)*
   - Momo-Quickpay-Hub (TypeScript repo, GitHub)
   - Momo-Quickpay-Mobile (TypeScript repo, GitHub)
   - Agritech (GitHub)
6. **WORMHOLE 2** (A → G).
7. **G · GAME UNIVERSE**:
   - **ASTRO-EDU** hero case study with press quotes from The Guardian (https://guardian.ng/features/limitless-space-institute-ihs-towers-visit-community-innovation-hub/) and ThisDayLive (https://www.thisdaylive.com/2024/10/04/community-innovation-hub-hosts-limitless-space-institute-ihs-towers-visit/)
   - **Astro-Drift mini-game** (R3F + Rapier): arrow keys / touch drag, fly ship through 5 rings, each ring reveals one fact about Erioluwa
   - VR Experience Poster card *(Figma URL or image — user to supply)*
   - Graphic-design lookbook (Canva / Church / Ceremony / Happy New Month sets scraped from old Webflow site)
8. **CONVERGENCE** — three universes collapse into one wordmark:
   - Testimonial marquee (3 testimonials carried over from old site)
   - Experience timeline (Yield Haven, TechinEdu, Nomba, Calculus, CIH)
   - Languages + hobbies micro-section (humanizes)
9. **CONTACT** — email, phone (NG + RW), socials, CV download, big CTA.
10. **FOOTER** — links to LinkedIn, Behance (/erioluwa), Instagram (@erioluwa_olowoyo), GitHub (Code-with-Gideon / Gidcode12), YouTube; Konami-code Easter egg unlocks a hidden 4th "Maker" universe (stretch).

## File structure (`C:\Users\HP\Desktop\portfolio\`)

```
app/
  layout.tsx                    # Root: smooth-scroll, grain, cursor providers
  page.tsx                      # Single-page scroll: Prelude → Hub → W → A → G → Convergence
  work/[slug]/page.tsx          # Deep case-study pages (MDX-driven)
  globals.css
components/
  prelude/
    WAGLoader.tsx               # Dot → W → A → G assembly
    NameSplit.tsx               # Wordmark with split halves
  hub/
    PortalTrio.tsx              # Three clickable portals + hover preview
  universes/
    web/{BlueprintGrid,ProjectCard,WebUniverse}.tsx
    app/{PhoneScene,AppCard,AppUniverse}.tsx           # R3F phone
    game/{SpaceScene,AstroDrift,GameUniverse,LookBook}.tsx  # R3F + Rapier
  wormhole/Wormhole.tsx         # R3F shader transition
  convergence/{TestimonialMarquee,ExperienceTimeline,ContactCTA}.tsx
  shared/
    SmoothScroll.tsx            # Lenis wrapper
    Cursor.tsx                  # Custom cursor (dot + magnet ring)
    Grain.tsx                   # SVG noise overlay
    SectionHeading.tsx
    UniverseTheme.tsx           # Sets accent var per scroll position
content/
  work/*.mdx                    # One MDX per project (placeholders + frontmatter)
  testimonials.json
  timeline.json
  socials.json
lib/
  animations.ts                 # Shared GSAP timelines
  lenis.ts
  seo.ts
public/
  fonts/                        # Self-hosted variable fonts
  images/work/...               # Scraped from old Webflow site (Canva/Church/Ceremony)
  models/                       # GLTF for phone + ship
  grain.png
next.config.mjs
tailwind.config.ts
tsconfig.json
package.json
README.md                       # How to add Figma URLs + screenshots
```

## Build phases (ship-fast plan, ~7–9 focused days)

1. **Day 1 — Foundation.** Scaffold Next.js + TS + Tailwind v4. Install R3F/drei/postprocessing/GSAP/Lenis/Framer-Motion/Rapier/MDX. Global tokens, grain, custom cursor, Lenis smooth scroll, route shell.
2. **Day 2 — Prelude + Hub.** WAGLoader animation, NameSplit, PortalTrio with hover states, about blurb.
3. **Days 3–4 — Web Universe.** BlueprintGrid, ProjectCard with scroll-reveal, MDX-driven case-study modal, plumb in 5 W projects with placeholders for Figma URLs.
4. **Day 5 — App Universe.** R3F PhoneScene with drag-spin, AppCard grid, in-phone scroll-sync, MDX placeholders for 4 A projects.
5. **Days 6–7 — Game Universe + Astro-Drift.** SpaceScene (particles, starfield), Astro-Drift game (Rapier physics, 5 rings, fact reveals), ASTRO-EDU case study with press quotes, LookBook for graphic sets.
6. **Day 8 — Wormholes + Convergence.** Two wormhole transitions, testimonial marquee, experience timeline, contact, footer.
7. **Day 9 — Polish.** Mobile breakpoints, `prefers-reduced-motion` fallbacks (skip wormholes, freeze 3D), Lighthouse pass (LCP < 2.5s target), SEO + Open Graph, README with Figma-URL + image instructions, build verification.

## What Erioluwa supplies manually (clearly marked in code)

| Where | What | Marker |
|---|---|---|
| `content/work/save-the-nature.mdx` | Figma URL | `figmaUrl: "FIGMA_URL_HERE"` |
| `content/work/nike-landing.mdx` | Figma URL | `figmaUrl: "FIGMA_URL_HERE"` |
| `content/work/alarm-neomorphism.mdx` | Figma URL | `figmaUrl: "FIGMA_URL_HERE"` |
| `content/work/real-estate.mdx` | Figma URL | `figmaUrl: "FIGMA_URL_HERE"` |
| `content/work/vr-experience-poster.mdx` | Figma URL or image set | `figmaUrl: "FIGMA_URL_HERE"` |
| `content/work/kneasy.mdx` | 3–5 screenshots + 1-paragraph story | `images: [], story: "..."` |
| `content/work/astro-edu.mdx` | Demo video or GIF + 3–5 screenshots | `media: []` |
| `content/work/nomba.mdx` | Optional shots if available | `images: []` |
| `public/images/work/` | Drop graphic-design assets if scrape misses any | folder marker file |

(All MDX files will ship with placeholder copy I draft from his CV — he edits in place.)

## Defaults I'll commit to without re-asking

- **Palette:** ink `#0A0908`, bone `#F2F0E6`, per-universe accents (coral / mint / violet). No multi-stop gradients anywhere.
- **Type:** PP Neue Montreal (body) + Migra Italic (display); free fallbacks Inter + EB Garamond Italic if PP licensing is an issue.
- **Cursor:** dot + magnet ring on hover targets; hidden on touch devices.
- **Copy:** I draft hero + section blurbs from CV phrasing; he edits.
- **Scroll:** snap-to-universe but scrubbable; horizontal scroll within Web for project cards.
- **Social headshot:** silhouette + 3D avatar placeholder until he provides a real photo.

## Verification

End-to-end checks before declaring v1 done:
1. `npm run build` succeeds with zero TS errors and zero React hydration warnings.
2. `npm run dev` — manually traverse: Prelude → Hub → W → wormhole → A → wormhole → G → Astro-Drift completes → Convergence → Contact. All transitions reach 60fps on a mid-tier laptop.
3. Lighthouse on built output: Performance ≥ 85, Accessibility ≥ 95, Best Practices ≥ 95, SEO ≥ 95.
4. `prefers-reduced-motion: reduce` swaps wormholes for crossfades and freezes idle 3D — verified via DevTools emulation.
5. Mobile (375px, 414px): no horizontal overflow; phone-scene degrades to static image; Astro-Drift swaps to touch controls.
6. All 9 MDX project files render with placeholder content; each `FIGMA_URL_HERE` marker is greppable for Erioluwa to find and replace.
7. README walks Erioluwa through: adding Figma URLs, adding screenshots, changing palette, and deploying to Vercel.

## Stretch (post-v1, not in initial build unless time allows)

- Hidden "Maker" 4th universe behind Konami code (↑↑↓↓←→←→BA) showcasing photography / camping / travel content.
- View-source Easter egg: ASCII WAG logo in the HTML comments.
- `/cv` route as an animated, interactive resume version of `C:\Users\HP\Documents\CV.pdf`.
