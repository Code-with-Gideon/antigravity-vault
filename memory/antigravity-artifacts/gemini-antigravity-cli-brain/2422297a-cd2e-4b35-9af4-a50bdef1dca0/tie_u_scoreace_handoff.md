# Score Ace - TiE University Cohort 9 (Open Track) Handoff Kit for Becky

**Target Track:** **Open Track** (student-led startup with live product, under $25,000 in grants/prizes, zero equity raised)  
**Mentoring Chapter:** Select **`TiE Nairobi`** (mandatory per ALU C4E email)  
**Post-Submit Step:** Complete the **ALU C4E Application Confirmation Form** linked in the C4E email so C4E tracks and supports the team.  
**Team Roles (Keep Consistent Across Form, Pitch Deck & Website):**
* **Becky (ALU ML Student, Jan 2025 Intake):** Co-Founder & CEO (Growth, ML Evaluation & School Partnerships)
* **Erioluwa Gideon Olowoyo (ALU BSE Student, Jan 2025 Intake):** Co-Founder & CTO (Systems Architecture & Vision Engine)

---

## 1. One-Line Elevator Pitch (Under 25 Words)
> Score Ace (`scoreace.org`) is a smartphone-first AI exam grader that turns handwritten student scripts and bubble sheets into rubric-aligned scores and misconception analytics in minutes.

---

## 2. The Problem (120-150 Words)
Across African secondary schools and universities, and increasingly in introductory STEM courses worldwide due to generative AI cheating, high-stakes exams remain paper-based. A single teacher handling 100 to 300 students routinely spends 15 to 25 hours grading a single test cycle by hand. That bottleneck delays formative feedback for weeks, burns out educators, and hides class-wide learning gaps until final exams are already over.

Existing digital grading platforms (such as Gradescope) assume institutional budgets, reliable broadband, and flatbed bulk scanners unavailable to most African schools. Meanwhile, uploading handwritten student scripts directly to generic AI chatbots fails on uneven smartphone lighting, produces silent scoring hallucinations, and ignores teacher-specific marking guides (such as WAEC, NECO, or university rubrics). Teachers need fast smartphone grading they can actually audit and trust.

---

## 3. Our Solution & Technical Moat (150-180 Words)
Score Ace (`scoreace.org`) is a mobile-first hybrid assessment platform built around one strict reliability rule: **never guess silently**. Rather than forcing one generic AI model to handle every exam format, we separate objective items from handwritten open-ended responses under a shared analytics engine:

1. **Deterministic Computer Vision OMR Engine:** Using smartphone photos, our OpenCV pipeline runs ArUco perspective rectification, illumination normalization, and per-sheet ink calibration. When a bubble mark is smudged, faint, or crossed out, the engine refuses to guess and isolates only the ambiguous strip for quick human confirmation.
2. **Few-Shot Calibrated VLM Rubric Grader:** For handwritten theory, essays, and code-tracing scripts, our two-step vision-language pipeline grades against the teacher's exact marking guide and calibrates to teacher overrides in context.
3. **Topic-Level Misconception Dashboard:** Every graded stack automatically outputs per-question class weakness reports so teachers know which concepts to reteach immediately.

---

## 4. Traction, Benchmarks & Validation (100-130 Words)
* **Live Production Deployment:** Live web platform at **`scoreace.org`** and **`app.scoreace.org`** with a free starter tier for teachers across West and East Africa.
* **Controlled Technical Benchmarks (Submitted to ACM ITiCSE 2027, under review):**
  * **OMR Vision Engine:** Recorded **0 silent errors** across a 100-sheet camera-degradation benchmark (1,900 judged rows) while isolating 50 degraded rows for verification.
  * **Handwritten Rubric Calibration:** On a 20-script introductory computing benchmark, adding just 4 teacher-override calibration examples raised quadratic weighted kappa from **0.935 to 0.968**, cut scoring MAE by **33.3% (0.60 to 0.40 points)**, boosted within-1-mark agreement from **80.0% to 95.0%**, and caught **100% (2/2)** off-topic and blank scripts.

*(Note for Becky: Before submitting, insert your exact current active teacher/user count and any school pilot numbers you have verified.)*

---

## 5. Target Market & Business Model (100-120 Words)
* **Initial Beachhead:** Private secondary schools, exam prep centers (WAEC/NECO/JAMB/IGCSE), and large university STEM departments in Nigeria, Rwanda, and Kenya.
* **Freemium B2C-to-B2B Wedge:** Teachers adopt Score Ace free via a generous starter tier (`scoreace.org`), prove time savings on real continuous assessments, and pull us into school-wide B2B licenses.
* **Revenue Model:** Per-school / per-department termly SaaS subscriptions priced for African school budgets, plus usage-tiered exam credit packs for high-volume grading peaks. Hybrid architecture keeps unit costs low because deterministic OpenCV OMR runs at near-zero compute cost, reserving VLM inference strictly for open-ended written scripts.

---

## 6. Why TiE University & 6-Month Goals (90-110 Words)
We are applying to TiE University Cohort 9 through **TiE Nairobi** to bridge the gap from strong engineering and early teacher adoption to repeatable B2B school revenue across East and West Africa. Over the next six months, our priorities are:
1. Convert free teacher usage into our first paid multi-classroom school contracts in Rwanda and Nigeria.
2. Expand physical classroom benchmarks across real photocopied scripts and multi-subject rubrics.
3. Refine our pricing, school procurement playbook, and investor narrative with TiE Nairobi mentors ahead of pre-seed fundraising.

---

## 7. Quick Judge Q&A Prep Sheet for Becky
1. **"Why won't teachers just use ChatGPT or Gemini directly?"**  
   *Answer:* Generic chatbots grade one photo at a time, hallucinate silently on messy handwriting or crossed-out bubbles, cannot enforce consistent marking guides across 150 scripts, and do not output structured gradebooks or class misconception analytics. Our hybrid OpenCV + few-shot calibrated pipeline guarantees zero silent OMR errors and learns each teacher's exact grading strictness.
2. **"What are your unit economics per 100 scripts?"**  
   *Answer:* Objective OMR sheets run locally/deterministically in OpenCV for fractions of a cent; open-ended scripts use lightweight flash-tier vision-language calls (~2.3 seconds per script), keeping COGS low enough to sustain healthy margins even at African school SaaS pricing.
3. **"Who handles what on the team?"**  
   *Answer:* I lead ML rubric evaluation, school growth, and operations; my co-founder Erioluwa (BSE at ALU, 2026 Microsoft Imagine Cup Top Launch Startup co-founder with L-Guard) leads the OpenCV vision engine and full-stack architecture.
