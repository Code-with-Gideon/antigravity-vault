# DailO — Strict Grade Report (Group 22)

> **Assignment:** User Research and Design | **Total Points:** 90  
> **Graded as:** A very strict teacher who reads every word and checks every rubric line.

---

## Grade Summary Table

| # | Criteria | Max Pts | Score Given | Level |
|---|----------|---------|-------------|-------|
| 1 | Introduction & Mission Alignment | 5 | **4.0** | Proficient |
| 2 | Problem Statement & Hypothesis | 3 | **2.8** | Exemplary (minor issue) |
| 3 | Literature Review | 3 | **2.5** | Exemplary (borderline) |
| 4 | Competitor Analysis | 5 | **4.5** | Exemplary |
| 5 | Participant Recruitment & Interviews | 5 | **4.5** | Exemplary |
| 6 | Interview Execution, Ethics & Evidence | 10 | **6.5** | Proficient |
| 7 | Empathy Maps | 5 | **4.0** | Exemplary (borderline) |
| 8 | Persona(s) | 5 | **3.8** | Exemplary (borderline) |
| 9 | Journey Maps | 8 | **6.5** | Exemplary (borderline) |
| 10 | UVP & Reframed Problem | 5 | **4.0** | Exemplary (borderline) |
| 11 | Information Architecture & User Flow | 6 | **5.0** | Exemplary |
| 12 | Storyboards | 5 | **4.0** | Exemplary |
| 13 | Figma Prototype | 10 | **7.0** | Exemplary (borderline) |
| 14 | Citation, Originality & Formatting | 10 | **6.0** | Proficient |
| 15 | Team Member Contribution | 5 | **3.5** | Proficient |
| | **TOTAL** | **90** | **66.6 / 90** | **74%** |

---

## Detailed Criterion-by-Criterion Breakdown

### 1. Introduction & Mission Alignment (4.0 / 5) — Proficient

**What's good:** The intro uses real data (86% financial inclusion, 864M transactions, MTN subscriber counts) and ties DailO to ALU's GCGO framework. It establishes a clear mission around digital infrastructure and income for small traders.

**Why it lost 1 point:**
- The writing jumps between statistics without fully synthesizing *why* this matters socially and economically beyond stating the numbers. It reads more like a data dump than a cohesive narrative.
- The sentence "76% of adults have been taught" is vague — taught what? This weakens the analytical quality.
- The connection to **your specific team's mission** (personal missions of team members) is completely absent. The rubric says "aligned with a mission of community challenge" — the intro talks about Rwanda broadly but never says "our team's mission is X because we personally care about Y."

> [!IMPORTANT]
> **To hit Exemplary (5/5):** Add 2-3 sentences explicitly connecting DailO to your team's personal missions. Synthesize the data into a narrative arc: "Rwanda has X users → they face Y problem → this costs them Z → our mission is to fix this because [personal reason]." Fix the vague "76% taught" sentence.

---

### 2. Problem Statement & Hypothesis (2.8 / 3) — Strong Exemplary

**What's good:** Both are present, research-backed, and user-centered. The hypothesis is *testable* with a measurable target ("less than 20 seconds") and cites specific sources [8], [10], [12]. The plan to test on 10 people recording time + errors is concrete.

**Why it lost 0.2:**
- The problem statement could be sharper — it currently blends multiple issues (speed, errors, no data, fee confusion) in one paragraph. A single, crisp sentence followed by justification would be stronger.

> [!TIP]
> **To hit full 3/3:** Lead with one clear sentence: *"MoMo users in Rwanda lose money and time because the *182# menu forces them to type numbers manually under a 60-120 second timer, with no way to preview fees or verify recipients."* Then elaborate.

---

### 3. Literature Review (2.5 / 3) — Borderline Exemplary

**What's good:** Uses 7+ credible sources including government data (BNR, NISR), industry reports (GSMA, AfricaNenda), and peer-reviewed research (Sowon et al., Medhi et al.). Identifies a clear gap (no apps show fees before confirmation + no QR between users). The synthesis connecting USSD usability issues to the design rationale is strong.

**Why it lost 0.5:**
- The lit review is only about **half a page** of actual analysis. The rubric expects "max 1 page" — they gave you a full page and you didn't use it.
- Some claims lack proper synthesis — for example, the jump from "72 participants in Kenya and Tanzania" to DailO's Rwanda context is not explicitly bridged.
- The sentence about HCI and "low-literate participants" is interesting but feels dropped in without connecting it to your specific user base.

> [!IMPORTANT]
> **To hit full 3/3:** Expand to fill the full page. After each piece of evidence, add a sentence that says *"This finding directly supports DailO's design decision to [X]."* Bridge the Kenya/Tanzania study to Rwanda explicitly.

---

### 4. Competitor Analysis (4.5 / 5) — Exemplary

**What's good:** Reviews 6 direct competitors (MTN *182#, MoMo app, Faranga, Nokanda, Pebla, Dial It) and 2 indirect (My Airtel, Easy MoMo). Feature comparison table (Table 3) is excellent. Clear identification of market gaps (QR code, fee preview). Screenshots provided in Figure 1.

**Why it lost 0.5:**
- The "Gaps compared with DailO" column in Table 1 sometimes uses user review quotes loosely (e.g., "Users say..." from [15]) without distinguishing between verified facts and single user complaints.
- The analysis could be more explicit about *why* each gap matters to the user (connect back to interview findings).

> [!TIP]
> **To hit full 5/5:** After the feature comparison table, add a paragraph synthesizing: *"The gap analysis reveals that no existing competitor offers both fee preview AND QR code support. Based on our user interviews (Section 7), these are the exact pain points causing the most frustration."*

---

### 5. Participant Recruitment & Interviews (4.5 / 5) — Exemplary

**What's good:** 10 interviews conducted (meets the ≥10 threshold). Recruitment message is provided and reads naturally. Participant table (Table 4) shows excellent diversity: 5 men, 5 women, ages 20s-50s, across 7 Kigali neighborhoods, mix of MTN/Airtel, mix of Android/basic phones. Recruitment method (convenience + snowball) is documented.

**Why it lost 0.5:**
- No formal screening criteria document or recruitment email template beyond the script shown.
- Two interviews were by phone (P4, P9) — this is fine but deserved a brief justification for why.

> [!TIP]
> **To hit full 5/5:** Add one sentence explaining why phone interviews were used for P4 and P9. Include the full recruitment email/message as a separate appendix item.

---

### 6. Interview Execution, Ethics & Evidence (6.5 / 10) — Proficient

**What's good:** Ethics section covers purpose explanation, anonymity (P1-P10 numbering), no sensitive data collected (no PIN/balance/account), open-ended questions listed, and consent documented. Notes serve as primary evidence. Interview questions are listed.

> [!CAUTION]
> **Why it lost 3.5 points (this is the biggest hit):**
> - **No audio/video recordings.** The rubric explicitly asks for "Audio/Video Recordings from some of the interviews (include links)." The submission states "Interviews were not recorded" — this directly costs points.
> - **No formal consent forms.** The rubric's Exemplary level requires "consent forms." Only verbal consent is mentioned for P4, P8, P9, and implied consent for others. No actual consent form document is provided.
> - **No interview transcripts.** Only "notes" are referenced. The rubric wants "recordings/transcripts" for Exemplary.
> - **Evidence traceability is okay but not rich.** The submission references participant numbers (P1, P2, etc.) which is good, but the actual interview notes are behind a Google Drive "Link" that I cannot verify is populated.

> [!IMPORTANT]
> **To hit Exemplary (8+/10):** This is where you are bleeding the most points. You MUST:
> 1. Record at least 3-4 interviews (even short audio clips on a phone).
> 2. Create a simple consent form template (even a Google Form) that participants sign or verbally agree to on recording.
> 3. Upload interview notes/transcripts to the Google Drive and ensure the link is live and accessible.
> 4. Include the interview script as a separate PDF in the drive.

---

### 7. Empathy Maps (4.0 / 5) — Borderline Exemplary

**What's good:** Individual empathy maps for ALL 10 participants (P1-P10) — this exceeds the "at least 3-4" requirement. Aggregated empathy map (Table 5) is structured across all 4 quadrants (Says, Thinks, Does, Feels). Content is rich with direct participant references (e.g., "P1 checked the name twice," "P5's mistake when interrupted"). The closing synthesis sentence about speed vs. safety tension is strong analytical thinking.

**Why it lost 1.0:**
- The individual empathy maps are shown as a single figure (Figure 2) — I cannot verify the detail level of each individual map from the text extraction alone.
- The "Does" quadrant in the aggregated map has a grammatical error ("Users checks") and could be tighter.
- Some "Thinks" entries feel more like "Feels" entries (e.g., "A failed payment may still have taken money" is more of a fear/feeling than a thought).

> [!TIP]
> **To hit full 5/5:** Double-check quadrant placement — thoughts should be internal reasoning ("I wonder if..."), feelings should be emotions ("anxious," "frustrated"). Fix the grammar. Ensure each individual map is legible.

---

### 8. Persona(s) (3.8 / 5) — Borderline Exemplary

**What's good:** Single detailed persona (Aline Mukamana, market trader) synthesized from 8 of 10 participants (P1, P2, P4-P7, P9, P10). Sources are explicitly cited per characteristic. The decision to exclude P3 and P8 (feature phone users outside DailO's target) is justified. The quote sourcing is transparently explained (from SIIPS [8] since interviews weren't recorded).

**Why it lost 1.2:**
- Only ONE persona. The rubric's Exemplary says "1-2 highly detailed, realistic personas." Having a second persona (e.g., a feature-phone user who represents the users DailO *cannot* serve, or a younger tech-savvy user) would have been stronger.
- The persona's quote is NOT from your actual interviews — it's from a published report. The rubric explicitly wants "a direct, poignant quote from interviews." This is a notable weakness.
- Without seeing Figure 3, I cannot verify if all standard elements (photo, demographics, goals, frustrations, behaviors, environment) are present.

> [!IMPORTANT]
> **To hit full 5/5:** Add a second persona (e.g., a younger barber like P9 who is more tech-savvy but still frustrated by USSD). Use an actual paraphrased quote from your interview notes instead of the SIIPS report.

---

### 9. Journey Maps (6.5 / 8) — Borderline Exemplary

**What's good:** Maps the correct direct competitor (MTN *182# menu). References multiple sources (interviews, SIIPS [8], Sowon [10], MTN fee table [13], session limits [12]). Includes an emotional curve that "drops constantly." Pain points are mapped directly to DailO features in the last row — this is exactly what the rubric's Exemplary level demands ("Opportunities column explicitly lists specific, actionable features").

**Why it lost 1.5:**
- The description says the journey map includes pain points → DailO features, but I cannot verify from text alone whether ALL required components are present: Stages, Actions, Thoughts, Feelings (Emotional Curve), Pain Points, AND Opportunities. The text mentions emotional curve and pain points but doesn't explicitly confirm Thoughts and Actions columns.
- The map is described in one paragraph — a brief walkthrough of each stage would demonstrate deeper analysis.

> [!TIP]
> **To hit full 8/8:** Add a brief paragraph walking through 2-3 key stages of the journey map, explicitly naming the Stage → Action → Thought → Feeling → Pain Point → DailO Feature chain for each.

---

### 10. UVP & Reframed Problem (4.0 / 5) — Borderline Exemplary

**What's good:** The UVP is a single, clear sentence: *"DailO turns the *182# menu into one guided screen: pick a saved contact or scan a QR code, check the name and exact fee, and get a clear result, with no mobile data."* This is excellent — it states the benefit, the mechanism, and the differentiator. The problem is reframed from the user's perspective: *"She does not need another application. What she needs is a clear answer as to whether her payment was successful."*

**Why it lost 1.0:**
- The sentence "none of the apps we looked at could offer anything like that" is too bold and vague. Faranga already works offline with saved contacts — so the claim needs to be more precise about what's truly unique (QR + fee preview combination).
- The reframed problem is good but could show deeper empathy — it reads more like a design conclusion than an emotional reframing from the user's perspective.

> [!TIP]
> **To hit full 5/5:** Tone down the "none could offer anything like that" claim. Instead say: *"While Faranga and Pebla offer offline functionality, no competitor combines QR-code recipient selection with pre-confirmation fee display — the two gaps our research identified as most critical."*

---

### 11. Information Architecture & User Flow (5.0 / 6) — Exemplary

**What's good:** IA diagram provided (Figure 5) showing home screen with 4 primary functions (Send Money, Generate QR, Buy Airtime, Purchase Data) — follows "Focused Navigation" principle as stated. User flows provided for onboarding (Figure 6), send money recipient selection (Figure 7), and send money amount/fee/review/result (Figure 8). Error states are explicitly mentioned (invalid number, unreadable QR, wrong PIN, low balance, timeout). Three separate flow diagrams is thorough.

**Why it lost 1.0:**
- The flows mention error states but do I can't verify whether decision diamonds and alternate paths are properly diagrammed (text extraction limitation).
- No explicit mention of connecting the IA decisions to user research findings. The rubric says "justified by user research" for Exemplary.

> [!TIP]
> **To hit full 6/6:** Add a sentence before the IA diagram: *"The home screen shows only four buttons because our interviews revealed that users like P6 and P8 get confused by complex menus (Section 7). This follows the Choice principle of IA."*

---

### 12. Storyboards (4.0 / 5) — Exemplary

**What's good:** 8-panel storyboard (meets the 6-8 requirement). Uses the primary persona (Aline, the GreenGrocer). Panels 1-3 show the problem (leaving menu to find number, session timeout, unexpected fee band). Panels 4-8 show discovering DailO and paying successfully with no data. Narrative structure is clear: problem → discovery → resolution.

**Why it lost 1.0:**
- Cannot verify from text whether characters, setting, and emotions are visually depicted in Figure 9.
- The written description is brief — more narration of the emotional journey (Aline's frustration → relief) would strengthen it.

> [!TIP]
> **To hit full 5/5:** Add captions under each panel describing the emotion: *"Panel 3: Aline is frustrated — the session timed out and she doesn't know if her money was sent."*

---

### 13. Figma Prototype (7.0 / 10) — Borderline Exemplary

**What's good:** 16 screens (exceeds the >10 requirement). Covers onboarding to task completion. Design system described (deep indigo, white cards on light grey, accent for warnings, single type scale). Specific screens mapped to research: screens 14-16 address fee display, review step, and clear success result. Home screen's 4 task buttons address navigation pain point. Send Money screen combines number field + QR scanner + Recents/Favorites.

**Why it lost 3.0:**
- The Figma link just says "Link" — if this is not a live, clickable hyperlink in the actual PDF, this is a **significant** point deduction. The rubric requires a "Live, shareable link to your interactive Figma prototype (clickable hyperlink)."
- Design decisions are described but not *explicitly traced* to specific empathy map/journey map insights with citations (e.g., "This button placement was informed by P5's frustration with...").
- Cannot verify interactivity level (buttons working, navigation, transitions, form fields) without accessing the prototype.

> [!CAUTION]
> **To hit Exemplary (8+/10):** 
> 1. **CRITICAL:** Ensure the Figma link is an actual clickable URL, not just the word "Link."
> 2. In the reflection or prototype section, add explicit traceability: *"The 'Recents & Favorites' feature on the Send Money screen (Screen 7) was designed because P1, P3, and P7 all reported saving numbers as contacts to avoid retyping (Section 7, Empathy Map 'Does' quadrant)."*

---

### 14. Citation, Originality & Formatting (6.0 / 10) — Proficient

**What's good:** 22 references in IEEE format. In-text citations are used throughout ([1], [2], etc.). Sources include government reports, academic papers, industry reports, and app store listings. References section is well-organized.

**Why it lost 4.0:**
- **Formatting violations:** The rubric says "Use Times New Roman font size 12, single-spaced." I cannot verify the font from text extraction, but this must be checked.
- **Bullet points used:** The rubric explicitly says *"Avoid using bullet points or numbers to write content in your proposal. Instead, use paragraphs."* Section 2 (Project Goals) uses bullet points. This is a direct violation.
- **"Link" placeholders:** Multiple sections use the word "Link" instead of actual clickable URLs (Figma prototype, contribution tracker, interview evidence). This is a formatting issue.
- **Minor grammar issues:** "Users checks" (Section 8), "she is faces with" (Section 14), inconsistent spacing.
- **Page numbers present** (good), but no labeled tables/figures consistently (some have captions, some don't).

> [!CAUTION]
> **To hit Exemplary (8+/10):**
> 1. **Remove ALL bullet points** from Section 2 and rewrite as paragraphs.
> 2. Replace every "Link" placeholder with an actual clickable URL.
> 3. Proofread for grammar errors.
> 4. Verify font is Times New Roman, size 12, single-spaced.
> 5. Ensure every table and figure has a proper label.

---

### 15. Team Member Contribution (3.5 / 5) — Proficient

**What's good:** Table 6 clearly lists each member's responsibilities. Meeting screenshots (Figures 11-14) show the team working together on report drafting, interview evidence, contribution tracker, and IA/user flows. Contribution tracker is referenced.

**Why it lost 1.5:**
- The contribution tracker link says "Link" instead of an actual URL.
- No evidence of who *led* the project beyond listing Wisdom as "Project lead." The Exemplary level requires evidence of "Initiated meetings, delegated tasks, and ensured team momentum."
- Cannot verify if the tracker has detailed entries (hours, tasks, dates) without accessing it.

> [!TIP]
> **To hit full 5/5:** Make the tracker link clickable and ensure it has detailed entries (date, task, hours, status) for each member. Add a brief paragraph describing how the team coordinated (e.g., "We held 8 meetings over 2 weeks; Wisdom led sprint planning while tasks were tracked in our shared spreadsheet").

---

## Priority Improvements (Ranked by Point Impact)

| Priority | Fix | Points Recoverable |
|----------|-----|---------------------|
| 🔴 1 | Record at least 3-4 interview audio clips + add consent forms | +2.0 to +3.0 |
| 🔴 2 | Replace ALL "Link" placeholders with actual clickable URLs | +1.5 to +2.0 |
| 🔴 3 | Remove bullet points from Section 2, rewrite as paragraphs | +1.0 to +1.5 |
| 🟡 4 | Add explicit research-to-design traceability in prototype section | +1.0 to +1.5 |
| 🟡 5 | Add a second persona | +0.5 to +1.0 |
| 🟡 6 | Expand literature review to fill the full page with synthesis | +0.3 to +0.5 |
| 🟡 7 | Add personal mission connection in the introduction | +0.5 to +1.0 |
| 🟢 8 | Fix grammar errors throughout | +0.5 |
| 🟢 9 | Add stage-by-stage walkthrough of journey map | +0.5 to +1.0 |
| 🟢 10 | Add emotional captions to storyboard panels | +0.3 to +0.5 |

> [!NOTE]
> **If all fixes above are applied**, the score could realistically jump from **66.6/90 (74%)** to approximately **78-82/90 (87-91%)**. The biggest single lever is fixing the interview evidence and formatting compliance.

---

## Bottom Line

The submission shows genuinely strong research work — 10 real interviews across 7 neighborhoods, a thorough competitor analysis with 8 products reviewed, and a well-thought-out design rationale. The *content quality* is mostly Exemplary. 

**Where it bleeds is execution and compliance:** missing recordings, "Link" placeholders instead of real URLs, bullet points where paragraphs were required, and a single persona where two would be stronger. These are all fixable before the deadline without rewriting the core content.
