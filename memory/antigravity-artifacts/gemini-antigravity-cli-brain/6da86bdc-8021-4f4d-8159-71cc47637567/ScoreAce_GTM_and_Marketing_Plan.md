# Score-Ace Go-To-Market, Brand & Growth Engine Plan

## Executive Verdict (Strict Advisor Audit)

Right now, pushing traffic to `scoreace.org` is like pumping water into a bucket with five big holes in the bottom. Before you post a single Reel or send a single cold email, fix the leaks found directly inside your live codebases (`ScoreAceWaitlist` and `score-ace`).

### 5 Live Funnel Leaks Found in Your Code Today

| # | Leak Location (Verified in Code) | What Breaks Today | Exact Fix Before Launch |
| :--- | :--- | :--- | :--- |
| **1. Dead School Contact Form** | [contact/page.tsx](file:///C:/Users/HP/ScoreAceWaitlist/app/contact/page.tsx#L47-L76) | Clicking **"Get School License"** sends principals to `/contact`, where `<form action="#">` has `<Button type="button">Send Message</Button>` with zero handler. Clicking submit does nothing. Every B2B school lead dies silently. | Wire `/contact` to a working Resend API route (`info@scoreace.org` + `olowoyoerioluwa@gmail.com`) AND place a direct **WhatsApp Click-to-Chat** button right beside it. |
| **2. Massive Pricing Contradiction** | [pricing-section.tsx](file:///C:/Users/HP/ScoreAceWaitlist/components/pricing-section.tsx#L118-L166) | Live site says **School Subscription = `600 Fr` (`₦600` / `$0.45`) / student / term** and **Teacher Credits = `25 Fr / script`**. Your ASC27 deck says **`RWF 3,500 / student / term`** and **`RWF 100 / script`**. At `600 Fr / term` for unlimited scans, raw AI API compute (~RWF 450/student) wipes out your margin. | Lock ONE unified price table across `scoreace.org`, portal, and deck before marketing starts. |
| **3. Zero Self-Serve Checkout** | [backend/main.py](file:///C:/Users/HP/score-ace/backend/main.py#L357-L422) | New teachers get `10` free starter scans (`total_credits=10`). After Scan #10, there is no Paystack, Flutterwave, or MTN MoMo checkout route. Only `/billing/redeem-promo` and manual admin credit top-ups exist. | Do NOT wait months for payment gateway approval. Turn your existing `/promos` system into a **Concierge Top-Up Loop**: when a teacher hits 0 credits, show MTN MoMo / Bank Transfer instructions + 1-tap WhatsApp receipt button -> you send back a single-use `200`-credit promo code in 60 seconds. |
| **4. Credibility & Copy Gaps** | [testimonials-section.tsx](file:///C:/Users/HP/ScoreAceWaitlist/components/testimonials-section.tsx#L26-L90), [layout.tsx](file:///C:/Users/HP/ScoreAceWaitlist/app/layout.tsx#L13-L64), [contact/page.tsx](file:///C:/Users/HP/ScoreAceWaitlist/app/contact/page.tsx#L39) | Website shows placeholder ChronoTask floating sticky notes (`"Take notes..."`), synthetic teacher testimonials (`Mr. Olamide T.`, `Dr. Kwame O.`), em dashes in SEO meta tags, `"Lagos, Nigeria"` only (missing Kigali HQ), and an unpolished OG share card. | Replace fake quotes with real alpha proof (`250+ handwritten scripts graded`, real before/after scanned exam photo), list **Kigali & Lagos**, fix OG card, and strip em dashes. |
| **5. Unfinished Brand Unification** | [ScoreAce_Brand_Manual.html](file:///C:/Users/HP/score-ace/ScoreAce_Brand_Manual.html) | Landing page uses bright green (`#22c55e`) + Geist; Portal uses `#085E00` + Outfit; circular text logo turns blurry below 48px. | Pick your winning concept (`A`, `B`, `C`, or `D`) and palette from the interactive brand manual and sync both repos + social bios. |

---

## Tool & Reference Teardown (Honest Research Verdict)

### 1. Verdict on `ethanplusai/sellbird` (Open-Source Outbound Agent)

Think of Sellbird like an automated postman who reads a business's storefront window, verifies the owner's mailbox, writes a short plain note, and waits for your thumbs-up before dropping it in the slot.

* **What IS genuinely useful from Sellbird for Score-Ace:**
  1. **Strict Anti-Hype Copy Rules:** Short plain-text cold emails (under 90 words), zero buzzwords ("revolutionary", "game-changer"), zero exclamation marks, opening with one real fact about *that specific school*.
  2. **Human Approval Gate:** Nothing sends without your click.
  3. **Domain Protection:** Sending cold emails from a **separate warmed-up domain** (like `tryscoreace.org`), never from `info@scoreace.org`.
* **Where Sellbird WILL FAIL if used blindly in Rwanda & Nigeria:**
  1. **Discovery Misses 80% of Real Schools:** Sellbird scrapes OpenStreetMap and corporate websites. Most private secondary schools in Kigali and Lagos have outdated websites, use Facebook pages, or hide principal emails behind generic `info@` or `admissions@` addresses.
  2. **Cold Email Alone Is Weak in African Schools:** A secretary checks `info@school.rw` once a week. In Kigali and Lagos, **WhatsApp + Live 10-Script Demo + Physical Drop-in** beats pure cold email by 10x.
  3. **Spam Blacklist Risk:** If you hook Sellbird directly to `info@scoreace.org` without 14 days of mailbox warmup, Google and Microsoft will flag your main domain, pushing your portal's Resend OTP signup emails straight into Spam.
* **Verdict:** Steal Sellbird's **writing discipline, verification flow, and approval workflow**, and adapt it into a lightweight **Kigali + Lagos School Outreach Engine (Email + WhatsApp + Walk-in)** instead of burning two weeks debugging OpenStreetMap scraping and cold-SMTP warmup for US roofers.

---

### 2. Visual Teardown of `@thejimmy.vision` Reference Reel (`DgbNmOBo1ra`)

We extracted 8 keyframes from `https://www.instagram.com/reel/DgbNmOBo1ra/` (`31.3s`, `60fps`, `1080x1920`).

![Storyboard frames from @thejimmy.vision Instagram Reel](C:/Users/HP/.gemini/antigravity-cli/brain/6da86bdc-8021-4f4d-8159-71cc47637567/ig_ref_DgbNmOBo1ra_storyboard.png)

* **Why this Reel actually hooks viewers (and why most SaaS ads get skipped):**
  1. **The "Raw Over-the-Shoulder Laptop" Wrapper:** Instead of uploading a sterile screen export, the creator filmed a **MacBook sitting in a moody green-lit room** playing a crisp `16:9` SaaS motion video inside After Effects, with a native white Instagram text pill anchored at the top (`"What if your business has one video to sell your product"`). That raw studio desk look bypasses instant ad-blindness on TikTok and Reels.
  2. **Inside the Screen (High-Contrast Kinetic Motion Style):** Deep dark forest-teal canvas (`#0B2C32`), crisp white floating UI modals scaling rapidly on camera cuts, neon-lime highlight blocks behind single anchor words (`"verified"`, `"commit"`), and a clean node fan-out diagram (`[Deal / Fund / Investors / KYC / Payments] -> You're the one`).
  3. **The Hidden Catch for Score-Ace:** Motion graphics like this impress **startup founders, investors, and tech Twitter**, while **secondary school teachers** stay skeptical until they see real messy handwriting get graded on an actual phone camera. You need **BOTH**: the `@thejimmy.vision` studio showcase (for brand prestige, LinkedIn, principals, and viral tech reach) AND raw phone-camera proof videos (for teacher conversions).

---

## The 4-Pillar Score-Ace Growth Plan (First 500 Teachers & First 10 Paid Schools)

### Pillar 1: The Creative Video Engine (Zero Ad Spend, 3 Repeatable Formats)

You already have [scoreace_motion_ad_v3_16x9.mp4](file:///C:/Users/HP/.gemini/antigravity-cli/brain/6da86bdc-8021-4f4d-8159-71cc47637567/scoreace_motion_ad_v3_16x9.mp4) and [scoreace_motion_ad_v3_9x16.mp4](file:///C:/Users/HP/.gemini/antigravity-cli/brain/6da86bdc-8021-4f4d-8159-71cc47637567/scoreace_motion_ad_v3_9x16.mp4) sitting ready on disk. Stop keeping them on your hard drive.

1. **Format A: The "Green-Room Laptop Showcase" (`@thejimmy.vision` Clone - For Prestige & Shares)**
   * **What we build:** A brand-new **Score-Ace Motion Ad v4 (`16:9` Dark-Emerald Kinetic Edition)** using the exact dark forest canvas + floating white UI zoom cards + electric-mint keyword pills + node fan-out (`[Handwritten Essays / Math Steps / Biology Diagrams / OMR / Custom Rubrics] -> Graded in Minutes`).
   * **How you film it in 5 minutes:** Play `v3` or `v4` full-screen on your laptop in a dark room with green screen/LED desk glow (just like the storyboard above), record with your phone slightly angled over the keyboard, and slap a native top hook pill:
     * *Hook 1:* `"What if teachers never spent another Sunday night marking 240 exam scripts"`
     * *Hook 2:* `"We built an AI in Kigali that reads real African student handwriting from a phone photo"`
2. **Format B: The "Messy Handwriting Live Test" (Highest Teacher Conversion Format)**
   * **How you film it:** Zero fancy animation. Put a genuinely ugly handwritten secondary exam paper on a desk. Film a single uncut 20-second screen-and-desk shot: snap photo -> live timer (`9 seconds`) -> AI breaks down Q1/Q2/Q3 against the rubric -> teacher taps override on one mark -> export CSV.
   * **Comment Trigger:** *"Comment your hardest subject (Physics, Math, Biology) or DM us your worst student's handwriting and we will grade it on video."*
3. **Format C: "Sunday 11 PM Teacher POV" (Short Relatable Virality)**
   * 12-second loop: tall stack of exercise books next to a bedside lamp -> cut to phone snap -> cut to clean marksheet exported -> CTA: *"Use code `KIGALI50` or `LAGOS50` at scoreace.org to grade your whole next class free (50 scripts)."*
4. **5-Channel Native Repurposing (Every Video, Same Day):**
   * Post natively (no watermarks) to **TikTok**, **Instagram Reels**, **YouTube Shorts**, **LinkedIn (founder personal profile + Score-Ace page)**, and **WhatsApp Status** (where teachers actually forward clips to school staff groups).

---

### Pillar 2: The "Africanized Sellbird" B2B School Engine (Kigali First, Lagos Second)

Since you and Becky live in Kigali, you have an unfair ground advantage over every remote SaaS startup.

1. **Build a Clean 100-School Target Sheet (`50 Kigali` + `50 Lagos`):**
   * Expand [Target_Schools_Lead_List.md](file:///C:/Users/HP/.gemini/antigravity-cli/brain/6da86bdc-8021-4f4d-8159-71cc47637567/Target_Schools_Lead_List.md) (currently 10 elite international schools) to include **40 mid-tier private REB/Cambridge secondary schools in Gasabo, Kicukiro, and Nyarugenge** (schools charging RWF 200k-600k/term feel teacher marking pain far sharper than tiny elite IB schools!).
   * Capture 4 columns per school: `Principal / Director of Studies Name`, `Email`, `WhatsApp / Office Phone`, `Curriculum (REB / Cambridge / WAEC)`.
2. **The Irresistible Wedge Offer (Zero-Risk 10-Script Parallel Test):**
   * Never ask a principal to "buy a subscription" cold. Pitch this exact 10-minute challenge:
     > *"Give us 10 past exam scripts your teachers already marked (cover student names). We will scan them live on a phone in front of your Director of Studies in 10 minutes. Compare our rubric marks side by side with your teachers. Zero cost, zero risk."*
3. **The 7-Day Multi-Touch Sequence (Sellbird Style + WhatsApp + Boots on Ground):**
   * **Day 1 (Plain-Text Email via warmed secondary domain or founder personal outreach):** 65 words max, Sellbird anti-hype style, referencing the school's exact curriculum and offering the 10-script parallel test.
   * **Day 2 (WhatsApp Direct Message):** Short 2-line message + your crisp 26-second vertical demo video (`scoreace_motion_ad_v3_9x16.mp4`) sent to the Admissions / Academic Office WhatsApp number.
   * **Day 4 (LinkedIn DM):** Message the Head of Science, Director of Studies, or Academic Dean directly.
   * **Day 7 (Kigali Physical Drop-in):** Pick 3 private schools in the same Kigali sector every Tuesday/Thursday afternoon. Walk in with a **1-page printed School Pilot Brief** (with QR code) and run a 2-minute live script scan right at the desk.

---

### Pillar 3: The "Staffroom Trojan Horse" (Promo Code Viral Loop + ALU Network)

You already built `@app.post("/promos")` and `@app.post("/billing/redeem-promo")` in `backend/main.py`. Turn that backend code into your zero-budget growth engine:

1. **Channel-Tracked Promo Codes:**
   * Create active codes right in your Super Admin dashboard:
     * `REEL50` (for TikTok / IG Reels viewers -> 50 free scans = 1 full class!)
     * `KIGALI50` (for Kigali teacher WhatsApp groups)
     * `LAGOS50` (for Nigerian teacher Facebook/WhatsApp groups)
     * `ALU50` (for ALU alumni/student network referrals)
   * Every signup automatically logs which channel brought the teacher (`PromoCodeUsage`), giving you hard data on what works.
2. **Teacher-to-Principal "Forwardable Report":**
   * Once a teacher uses 20+ free scans, send them a clean 1-page PDF summary of their class topic weaknesses (`"72% of S2 failed Question 3 on Osmosis"`) with a 2-sentence script to forward to their Principal to unlock the school-wide license.
3. **ALU Campus & Alumni Multiplier:**
   * Tap your position as VP of ALU's MCF Scholars Representative Council and alumni circles: dozens of ALU students/graduates have family members who are school proprietors, principals, or HODs across Rwanda, Kenya, Uganda, and Nigeria.
   * Offer a simple **15% First-Term Referral Bounty** (paid only once the school pays its first term invoice!) to any student/tutor who books a confirmed 10-script demo with a real secondary school principal.
4. **Teacher Facebook & WhatsApp Communities:**
   * Join 10 active Nigerian and East African secondary teacher groups (Science/Math/WAEC/REB educator groups). Do NOT spam links (admins ban spam!). Instead, post a genuine 20-second video grading a real WAEC/REB past theory question and say *"Drop a messy handwritten answer photo in the comments and I will run our AI grader on it for free."*

---

### Pillar 4: Design & Brand Marketing Asset Kit (`/design` + `/brand`)

Once you lock your logo & palette choice in [ScoreAce_Brand_Manual.html](file:///C:/Users/HP/score-ace/ScoreAce_Brand_Manual.html), we produce a unified launch asset bundle:

1. **Social Profile Kit:** Matching high-contrast profile avatars (`1:1` new monogram), LinkedIn & X cover banners (`1584x396`, `1500x500`), and WhatsApp Business catalog banner.
2. **Updated WhatsApp / Link OpenGraph Card (`1200x630` PNG):** Replaces the messy legacy `opengraph-image` on `scoreace.org` so every shared WhatsApp link looks executive.
3. **3 High-Impact Educational Carousels (`1080x1350` PNG sets for IG & LinkedIn):**
   * *Carousel 1:* "240 Scripts. Sunday 11 PM. The Hidden Math of Teacher Burnout."
   * *Carousel 2:* "Can AI Actually Read Bad Student Handwriting? (5 Real Scripts Tested)."
   * *Carousel 3:* "How Schools Cut Grading Time by 90% Without Buying Student Laptops."
4. **Motion Ad v4 (`@thejimmy.vision` Kinetic Dark-Emerald Style, `16:9` + `9:16` 60fps MP4):** Built cleanly with our Chromium/GSAP studio pipeline so you can shoot the viral over-the-shoulder green-room laptop Reels immediately.
5. **1-Page Printable School Pilot Leave-Behind PDF (`markdown-doc-studio`):** Clean physical handout for Kigali school visits with QR code to your live demo & WhatsApp booking link.

---

## Mandatory What-If Risk Handling Matrix

| What-If Failure Scenario | Where It Breaks First | Early Detection Signal | Concrete Fallback / Guardrail |
| :--- | :--- | :--- | :--- |
| **1. A Reel goes viral (50k+ views) and floods free signups** | Gemini/vision API costs spike fast if bots or curious students spam signups. | Daily signup count jumps > 100/day or `scans_used` spikes in `/admin/dashboard`. | Keep default `total_credits=10` (caps cost at ~$0.10/signup), require OTP verification (already active), put a hard `max_uses` cap (e.g. `100` uses) on viral promo codes like `REEL50`, and pause promo codes with `/promos/{id}/toggle` if abused. |
| **2. Cold email domain gets blacklisted (Sellbird risk)** | `scoreace.org` lands in Spam, breaking teacher OTP login emails from Resend! | Open/reply rates drop to 0% or Resend bounce alerts fire. | **Never** send cold outreach from `scoreace.org`. Either buy a cheap sibling domain (`getscoreace.org` / `tryscoreace.org`, ~$10/yr) and warm it for 14 days, OR cap manual personalized emails to 15/day from a dedicated outreach inbox paired with WhatsApp. |
| **3. Teachers sign up, scan 1 blurry photo, get a bad score, and quit silently** | Bad lighting or sideways phone photos cause OCR errors, killing trust permanently. | Users sign up (`10` credits) and stop after `1` or `2` scans (`schools/me/usage`). | Message every single one of your **first 50 teacher signups** personally within 2 hours on email/WhatsApp asking to see their first scan; add a 10-second `"Good Photo vs Blurry Photo"` tip right inside the Upload Modal. |
| **4. Principals stall with "Come back next term" or "Ask MINEDUC"** | Long institutional sales cycles drain founder morale while exams pause over holidays. | Zero demos booked after 15 school approaches. | Always anchor on **Upcoming Term Exams / Mock Season** (January-March term in Rwanda & Nigeria!) and fall back immediately to **Individual Teacher B2C Packs (`RWF 100/script`)** so impatient teachers pay out of pocket while the principal decides. |
| **5. Founder bandwidth collapses (ALU classes + YMAU + Score-Ace)** | Trying to run Sellbird + daily filming + school walk-ins + coding simultaneously causes burnout and zero consistency. | Missed posting days or un-followed leads sitting stale > 48 hours. | Split roles cleanly with Becky: **Erioluwa** fixes the 4 website/funnel leaks + ships Motion Ad v4 + films 2 short raw script-test clips/week; **Becky** owns the 50-school Kigali tracker, WhatsApp follow-ups, and booking 3 physical school drop-ins/week. |

---

## 30-Day Execution Roadmap (Prioritized)

```
WEEK 1 (Days 1-7): PLUG THE LEAKS & LOCK BRAND
  [1] Pick winning logo + palette in ScoreAce_Brand_Manual.html
  [2] Fix dead /contact form + add WhatsApp Click-to-Chat
  [3] Unify Pricing on scoreace.org + remove fake testimonials + fix OG card
  [4] Add "Buy Credits via MoMo/WhatsApp Promo Code" flow in Portal
  [5] Create tracked Promo Codes (REEL50, KIGALI50, LAGOS50)

WEEK 2 (Days 8-14): LAUNCH CONTENT ENGINE & FIRST 25 SCHOOLS
  [6] Build & render Motion Ad v4 (@thejimmy.vision Dark-Emerald style)
  [7] Film 2 Over-the-Shoulder Laptop Reels + 2 Raw Messy-Handwriting Demos
  [8] Post across TikTok, IG Reels, YT Shorts, LinkedIn, WhatsApp Status
  [9] Launch 25-School Kigali Outreach (Email + WhatsApp + 3 Physical Visits)

WEEK 3 (Days 15-21): STAFFROOM LOOP & LIVE DEMOS
  [10] Run 10-script live parallel tests at 3-5 Kigali schools
  [11] Launch "Grade Your Worst Handwriting" challenge in 10 Teacher FB/WhatsApp groups
  [12] Activate 5-10 ALU student/alumni referral ambassadors (15% first-term bounty)

WEEK 4 (Days 22-30): KILL WHAT FLOPS, DOUBLE DOWN ON WINNERS
  [13] Audit PromoCodeUsage + school demo conversion numbers
  [14] Turn your first 2 real pilot teachers into real 30-second video testimonials
  [15] Convert 3-5 pilot schools onto paid term licenses before exam season
```

---

## Decisions Needed From You Before We Execute Step 1

> [!IMPORTANT]
> **Approve or adjust these 4 calls so we can start building immediately:**
> 1. **Brand Lock:** Which concept (`A: Ace Check`, `B: Ink Nib`, `C: Optical O`, or `D: Folded Seal`), name (`Score-Ace`, `ScoreAce`, or `Score Ace`), and palette from [ScoreAce_Brand_Manual.html](file:///C:/Users/HP/score-ace/ScoreAce_Brand_Manual.html) are we locking in for the website, portal, and marketing kit?
> 2. **Unified Public Price Table:** Should we update `scoreace.org` (`pricing-section.tsx`) right now to match your ASC27 deck (**`RWF 3,500 / ₦3,500` per student/term** and **`RWF 100 / ₦100` per script**), or do you want a different public launch price?
> 3. **WhatsApp Number for Instant Lead Capture:** What WhatsApp phone number (yours, Becky's, or a dedicated Score-Ace Business line) should replace the dead `/contact` submit button and handle MoMo/Transfer promo top-ups?
> 4. **First Creative Build Priority:** After fixing the live website leaks (Step 1), should we immediately build **Motion Ad v4 (`@thejimmy.vision` Dark-Emerald kinetic style)** + **the 3 Social Carousels + 1-Page Printable Kigali School Pilot PDF**, or start with the **50-School Kigali + Lagos Lead Database & Outreach Scripts** first?
