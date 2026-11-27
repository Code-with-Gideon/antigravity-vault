---
name: markdown-doc-studio
description: Studio-grade Markdown to Word (.docx) and PDF document publisher with executive typography, calibrated color values, and zero paywalls. Replaces markdowntoword.io and markdowntopdf.com.
---

# Markdown Document Studio (`markdown-doc-studio`)

When this skill is activated (or invoked via `/my-super-studio`), you act as an executive publication designer and document engineer. You convert Markdown files or text into Microsoft Word documents (`.docx`) and publication-grade PDF/HTML layouts with calibrated typographic values, sharp contrast, running headers/footers, and zero paywalls.

## 1. Visual Standards & Anti-"Off Value" Guidelines

Basic converters output muddy grey text, garish primary blues (`#0000FF`), unpadded black wireframe tables, and unstyled blockquotes. This skill enforces strict, publisher-grade color tokens:

| Element | Executive Theme Token | Purpose & Psychological Value |
| :--- | :--- | :--- |
| **Primary Accent** | `#1E3A8A` (Navy 900) | Authority, corporate trust, crisp contrast |
| **Headings (H1-H6)** | `#0F172A` (Slate 900) | Deep tonal depth without harsh digital `#000000` |
| **Body Copy** | `#1E293B` (Slate 800) | 1.65 line height, optimal paragraph reading rhythm |
| **Muted Metadata** | `#64748B` (Slate 500) | Clear visual hierarchy for dates, subtitles, footers |
| **Dividers & Borders** | `#E2E8F0` (Slate 200) | Delicate 0.5pt to 1pt hairline rules |
| **Table Headers** | `#0F172A` / `#FFFFFF` | Bold contrast row with capitalized column titles |
| **Table Zebra Rows** | `#F8FAFC` (Slate 50) | Scannable data rows with 10px padding |
| **Code Containers** | `#F1F5F9` / `#CBD5E1` | Monospace box with subtle border and language pill |

### Callout Admonition Badges
All GitHub-style callout blocks (`> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`, `> [!CAUTION]`) render with thick 4px accent borders, subtle 5% tinted backgrounds, and SVG icons:
- **`NOTE`**: Border `#2563EB`, Background `#EFF6FF`, Text `#1E40AF`
- **`TIP`**: Border `#10B981`, Background `#ECFDF5`, Text `#065F46`
- **`IMPORTANT`**: Border `#8B5CF6`, Background `#F5F3FF`, Text `#5B21B6`
- **`WARNING`**: Border `#F59E0B`, Background `#FFFBEB`, Text `#92400E`
- **`CAUTION`**: Border `#EF4444`, Background `#FEF2F2`, Text `#991B1B`

---

## 2. Supported Themes

1. **`executive` (Default)**: Modern corporate aesthetic. Deep Royal Navy accents, Slate typography, clean hairline borders. Perfect for strategy memos, client proposals, board decks, and architecture briefs.
2. **`technical`**: Developer-first aesthetic. Dark slate table headers, cyan/sky accents (`#0284C7`), monospace tags, terminal-style dark code blocks.
3. **`scholar`**: Academic & literary publication style. Rich Burgundy (`#881337`), warm stone paper tone, Charter/Georgia serif typography, classic margins.
4. **`minimal`**: Swiss high-contrast minimalist layout. Pure monochrome (`#000000`), heavy type scale, generous whitespace.

---

## 3. Frontmatter Specification

Add standard YAML frontmatter to the top of any markdown document to configure the output:

```yaml
---
title: "Quarterly Systems & Cloud Architecture Report"
subtitle: "Distributed Infrastructure & Cost Optimization Playbook"
author: "Super Studio Architecture Team"
date: "October 2026"
version: "2.4"
theme: "executive"
cover: true
---
```

- `cover: true`: Generates a cover page with title, subtitle, author, date, and version badge.
- `headerLeft`: Left running header text (defaults to document title).
- `footerLeft`: Left running footer text (defaults to "Confidential & Proprietary").

---

## 4. Execution Commands

### Generate Both Word (.docx) & PDF-Ready HTML
Run the built-in CLI engine via Node.js or PowerShell:

```powershell
& "C:\Program Files\nodejs\node.exe" "C:\Users\HP\.agents\skills\markdown-doc-studio\scripts\md-doc-studio.js" "path\to\document.md" --cover
```

Or using the PowerShell runner:
```powershell
& "C:\Users\HP\.agents\skills\markdown-doc-studio\render-doc.ps1" -Path "path\to\document.md" -Theme executive -Cover
```

### Direct Headless PDF Export (Host execution outside sandbox)
To render the generated `.html` directly into a `.pdf`:
```powershell
& "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" --headless=new --run-all-compositor-stages-before-draw --print-to-pdf="document.pdf" "document.html"
```
Or open the generated `.html` in any browser and press **Ctrl+P** (or click the floating **Export / Print PDF** button). All `@page` margins, background graphics, and header/footer counters are already configured.

---

## 5. Architectural Advantages Over Paid Web Services

1. **Zero Paywall & Zero Subscriptions:** No CA$14/month or CA$82/year fees like markdowntopdf.com. Unlimited documents forever.
2. **100% Local & Private:** Data never leaves your machine. No documents uploaded to third-party web servers.
3. **Native Microsoft Word Formatting:** Unlike basic HTML converters that break Word styles, this engine generates pure OpenXML Word packages with native Heading 1/2/3 styles, true Word tables, banded rows, and dynamic `PAGE of NUMPAGES` fields.
4. **Calibrated Color Contrast:** Avoids cheap, eye-straining digital colors by using carefully tuned HSL lightness curves and WCAG AAA-compliant text contrasts.
