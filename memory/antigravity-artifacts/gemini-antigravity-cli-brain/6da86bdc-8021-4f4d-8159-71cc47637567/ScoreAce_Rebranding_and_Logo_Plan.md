# Score-Ace Brand Identity & Minimalist Logo Redesign Plan

## Goal Description
Score-Ace is evolving from an early-stage project into an institutional AI grading platform competing on continental stages (ASC27 Semi-Finals, Mastercard Foundation EdTech Fellowship, YC). The current visual identity (a plain green circle with centered text) lacks distinctiveness and authority.

Following the design methodology of **logomaker.vn** (*"The Art of Minimalist Logo Design"*), this project redesigns the Score-Ace brand into an authentic, concept-driven visual identity where the wordmark itself communicates the product. The logo will not rely on a disconnected floating badge; instead, **the word is the picture**, merging exam grading, verification, and teacher empowerment into pure, timeless vector geometry.

---

## The Logomaker.vn Minimalist Methodology

The core design philosophy is adapted directly from the four pillars of *The Art of Minimalist Logo Design*:

```
[ Step 1: Find the Shared Shape ]
Look at the word "Score-Ace" and the object it represents. 
Identify the hidden geometry that exam grading, verification, and typography already share.
                │
                ▼
[ Step 2: Merge, Do Not Add ]
Grow the idea out of the letterform itself. 
Never place a detached graduation cap or bubble next to the name. 
A single stroke or letter carries the entire concept.
                │
                ▼
[ Step 3: One Word, One Idea ]
If a second idea appears, it belongs to another logo. 
Strictly one focal transformation per wordmark.
                │
                ▼
[ Step 4: Legibility First ]
Read the word first, then see the concept. 
The mark must work in flat monochrome black-on-white at 16px favicon resolution.
```

---

## 4 Minimalist Logo Concept Directions

### Concept A: The "Ace Check" (The Verification Crossbar)
* **Visual Hypothesis:** In the word **`Ace`**, the crossbar of the capital **`A`** is replaced with a single, upward-sweeping green verification checkmark (`✓`) that breaks subtly past the right stem.
* **Symbolism:** The teacher's decisive mark of excellence ("A" grade + verified accuracy).
* **Execution:** Crisp geometric sans-serif (custom glyph cuts on 45-degree angles).
* **Favicon / Monogram:** A solitary **`A`** whose crossbar is the verification tick.

### Concept B: The "Score Pen / Nib" (The Marking Tool)
* **Visual Hypothesis:** In **`Score-Ace`**, the hyphen **`-`** is crafted as a minimalist pen nib or checkmark that bridges "Score" and "Ace", or the terminal of the letter **`r`** in Score tapers into an ink stroke that flows directly into **`Ace`**.
* **Symbolism:** Moving seamlessly from handwritten paper script to digital assessment.
* **Execution:** Monoline stroke weight with optical kerning.
* **Favicon / Monogram:** An interlocking **`SA`** continuous monoline ligature.

### Concept C: The "Optical Focus" (The Vision Scanner)
* **Visual Hypothesis:** In the word **`SCORE`**, the letter **`O`** is crafted with four subtle hairline aperture notches (or an inner circular target point), evoking the mobile camera lens that captures and grades handwritten theory scripts.
* **Symbolism:** 100% score, focus, and computer vision reading student handwriting.
* **Execution:** Clean geometric circle with balanced negative space.
* **Favicon / Monogram:** The notched **`O`** with an embedded checkmark at its center.

### Concept D: The "Academic Monogram" (Institutional Seal)
* **Visual Hypothesis:** An architectural monogram combining a stylized **`S`** and **`A`** into an unbroken ribbon, evoking both an infinity loop of continuous learning and an "A+" grade stamp.
* **Symbolism:** Official, trustworthy, and institutional. Designed for ministries of education, principals, and examination boards.
* **Favicon / Monogram:** Works natively as a clean circular embossed seal or app icon.

---

## User Review Required

> [!IMPORTANT]
> **Preferred Brand Name Presentation:**
> Clarify whether the official brand name should be displayed as:
> 1. **Score-Ace** (Hyphenated, matching domain and legal setup)
> 2. **ScoreAce** (CamelCase, modern tech wordmark style)
> 3. **Score Ace** (Two separate words)

> [!WARNING]
> **Color Evolution:**
> The current bright lime green (`#16a34a` / `#22c55e`) looks like a generic utility app. We propose shifting to an **Institutional Forest Emerald** palette (`#064E3B` / `#0F5132`) paired with an **Electric Mint** accent (`#10B981`) and deep **Slate Charcoal** (`#0F172A`). This maintains green brand recognition while gaining ministry-level credibility.

---

## Open Questions

1. Which of the 4 design directions (Concept A, B, C, or D) resonates most with the vision for Score-Ace?
2. Should the primary deliverable include both a consumer-facing app icon (for teachers on mobile) and a formal institutional wordmark (for school boards and pitch decks)?
3. Do you want an interactive HTML brand manual (showcasing responsive logos, color codes, typography pairings, and SVG copy tools) directly in the project?

---

## Proposed Deliverables & Implementation Plan

### 1. Vector Logo Assets (SVG + High-Res PNG)
* **Primary Horizontal Lockup:** Wordmark + integrated concept mark for web headers, reports, and pitch decks.
* **Stacked / Vertical Lockup:** Centered logo for splash screens, mobile onboarding, and print collaterals.
* **App Icon & Favicons:** Standalone 512x512 app icon, 192x192 PWA icon, and 16x16 / 32x32 favicons.
* **Color Variations:**
  * Dark on Light (Full Color: Forest Emerald + Charcoal on White)
  * Light on Dark (Inverted: Electric Mint + White on Deep Slate)
  * Pure Monochrome Black (for black-and-white exam printouts and official stamps)
  * Pure Monochrome White (for dark mode interfaces)

### 2. Design Tokens & Color Palette Architecture
* **Primary Brand Colors:**
  * Deep Forest Emerald: `#064E3B` (Authority, trust, education)
  * Electric Mint Accent: `#10B981` (Verification, digital speed, UI highlight)
* **Neutral Foundations:**
  * Deep Slate: `#0F172A` (Primary text and high-contrast containers)
  * Slate Muted: `#64748B` (Secondary descriptions and meta labels)
  * Chalk White: `#FFFFFF` (Clean canvas)
  * Light Parchment: `#F8FAFC` (Card background and exam review canvas)
* **Feedback Signals:**
  * Correct / Pass: `#059669`
  * Needs Review / Marginal: `#D97706`
  * Incorrect: `#DC2626`

### 3. Typography Hierarchy
* **Brand Wordmark & Display Headings:** Plus Jakarta Sans / Inter Display (Geometric, clean, highly legible at small sizes).
* **UI & Body Copy:** Inter / System UI sans-serif.
* **Code & Monospace (Exam Tokens / Scores):** JetBrains Mono / Fira Code.

### 4. Interactive Brand Manual & Preview Center
* Generate an interactive, self-contained HTML brand manual (`brand_manual.html` in `score-ace`):
  * Live vector switcher (Concepts A, B, C, D)
  * Dark / light mode background testing
  * Favicon scale simulator (16px, 32px, 64px, 128px, 512px)
  * CSS design token copy board
  * Downloadable SVG asset generator

---

## Verification Plan

### Automated Checks
* Validate SVG markup for clean paths, zero raster artifacts, and standard viewBox coordinates.
* Run WCAG contrast compliance checks on the new color tokens (ensuring 4.5:1 minimum contrast for normal text and 3:1 for large display elements).
* Verify zero em-dash occurrences across all generated guidelines, SVG titles, and documentation.

### Manual Verification
* Test legibility of the favicon at 16x16 pixels in the browser tab.
* Preview the horizontal lockup inside the Score-Ace teacher portal navbar.
* Review the logo on white background, dark background, and sample photocopied exam paper backgrounds.
