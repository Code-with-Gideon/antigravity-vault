# PyCon DE & PyData 2027 - CFP & Financial Aid Execution Kit

**Conference:** PyCon DE & PyData 2027, Heidelberg Congress Center (HCC), Heidelberg, Germany  
**Dates:** **April 19 - 24, 2027** (Main conference talks: **April 20 - 22**; Masterclasses Apr 19; Sprints Apr 23-24)  
**CFP Portal (Pretalx):** `https://pretalx.com/pyconde-2027/` (closes **December 20, 2026 at 23:59:59 CET**)  
**Financial Aid Portal:** `https://pycon.de/financial-aid/` (closes **December 27, 2026 at 23:59 CET** - **apply immediately after submitting your CFP!**)  
**Notifications:** Financial Aid ~**January 20, 2027**; CFP Decisions **February 10, 2027**  
**ALU ELF 8-Week Cutoff:** **February 23, 2027** *(tight 13-day window after Feb 10 CFP notification - prepare Schengen visa appointment early!)*

---

## 1. Anti-Rejection Guardrails (Verified From Live PyCon DE Rules)

1. **Zero Commercial Pitching:** PyCon DE explicitly rejects vendor sales pitches. Keep the proposal focused 100% on **open Python engineering patterns** (OpenCV geometry, illumination math, Pytest camera-degradation harnesses, and deterministic few-shot VLM calibration in FastAPI). Mention Score Ace only as the real-world motivation, never as an ad.
2. **Open-Source Reproducibility:** Reviewers expect attendees to walk away with reusable Python patterns and code. Commit to releasing a clean, standalone open-source repo (`never-guess-cv-vlm-demo`) with the synthetic degradation harness and benchmark notebook ahead of April 2027 (without exposing any private commercial secrets).
3. **In-Person Only:** Accepted speakers must present on-site in Heidelberg and receive **1 complimentary on-site conference ticket**.
4. **Apply for Financial Aid Right After Submitting CFP:** PyCon DE explicitly advises submitting your Financial Aid request **immediately after your CFP**, NOT waiting for February acceptance! The **Intercontinental Travel Grant** provides **up to EUR 650 travel reimbursement + free on-site ticket + pre-booked shared hotel near HCC (with visa documentation!)**.

---

## 2. Exact Pretalx Form Copy-Paste Sheet (`https://pretalx.com/pyconde-2027/`)

### Session Metadata
* **Session Type / Duration:** `Talk (30 minutes)` *(higher acceptance volume than 45-min slots)*
* **Track:** `Applied AI & Data Engineering`
* **Sub-Topic Tags:** `Computer Vision & Spatial Computing`, `Generative AI, LLMs & Audio/NLP`
* **Audience Level:** `Intermediate`
* **Language:** `English`

### Proposal Title
```text
Never Guess Silently: Hybrid OpenCV and Few-Shot VLM Grading Pipelines in Python
```

### Public Abstract (Published As-Is in Program - 148 Words)
```text
Vision-language models (VLMs) make it tempting to throw messy real-world documents at a single multimodal prompt and hope for the best. In high-stakes domains like grading paper-based computing exams from smartphone photos, that shortcut fails quietly: uneven shadows, crumpled corners, and faint pencil marks trigger silent scoring hallucinations that erode user trust.

This talk presents a practical Python architecture built around one strict invariant: never guess silently. Using OpenCV, NumPy, FastAPI, and reproducible Pytest degradation harnesses, we separate deterministic geometry (ArUco homography, ring-relative illumination cancellation, per-sheet median ink calibration, and confidence-gated review crops) from open-ended handwritten reasoning handled by a two-step VLM calibrated with in-context human overrides.

Attendees will leave with concrete Python patterns, synthetic failure-injection testing techniques, and real benchmark data showing zero silent OMR errors across 1,900 rows and a 33% MAE drop on handwritten scripts using just four calibration examples.
```

### Detailed Description & Outline (For Reviewers - 30-Minute Breakdown)
```text
### Problem Statement & Audience Relevance
Python engineers shipping multimodal AI apps frequently over-rely on end-to-end VLM calls for tasks that mix structured visual layout with open-ended semantics. Paper-based exam grading in resource-constrained classrooms (and increasingly in large university CS courses returning to paper exams to counter generative AI) is a sharp real-world stress test: smartphone captures introduce perspective skew, shadow gradients, photocopier bleed, and smudged erasures, while teachers cannot afford silent grading errors.

### Technical Solution & Talk Outline (30 Minutes)
1. **Why Pure-VLM Document Pipelines Fail Quietly (4 min):** Concrete failure modes on smartphone photos (faint marks, crossed-out answers, API cost scaling across 200+ scripts) and introducing the "never guess silently" engineering contract.
2. **Deterministic Vision in OpenCV + NumPy (10 min):** Live walkthrough of a four-stage Python OMR pipeline:
   - ArUco 4x4 fiducial detection and perspective homography rectification.
   - Ring-relative background illumination cancellation (handling uneven desk shadows without global threshold breakage).
   - Per-sheet median ink calibration to adapt to light pencil vs. heavy pen pressure.
   - Strict confidence-margin gating that isolates ambiguous rows as cropped PNG review strips instead of fabricating answers.
3. **Testing Vision Systems Like Backend Code (5 min):** Building a Pytest synthetic camera-degradation harness (60 clean + 40 adversarial sheets: perspective warp, shadows, photocopier noise, double marks, faint fills; 1,900 judged rows) asserting a hard CI gate of `silent_errors == 0`.
4. **Few-Shot Calibrated VLM Rubric Grading in FastAPI (7 min):** Moving from zero-shot prompts to a deterministic (`temperature=0.0`) two-step vision-language pipeline calibrated with four human-override examples. Empirical CS1 benchmark walkthrough (quadratic weighted kappa 0.935 -> 0.968, MAE 0.60 -> 0.40 points, within-1-mark agreement 80.0% -> 95.0%, 100% blank/off-topic rejection) plus inspecting the single residual failure case.
5. **Key Takeaways & Open-Source Starter Pattern (4 min + Q&A):** Decision checklist for when to use deterministic OpenCV vs. VLMs, how to design human-deferral payloads in FastAPI, and pointers to a standalone open-source Python benchmark repository.

### What Attendees Will Learn
- How to combine deterministic OpenCV preprocessing with LLMs/VLMs to eliminate silent vision errors and slash API spend.
- How to write automated synthetic-degradation regression tests in Pytest for computer vision pipelines.
- How small in-context human-override calibration sets measurably improve VLM scoring agreement (QWK and MAE).
```

### Notes for Reviewers (Private Box)
```text
This is original, previously unpresented engineering work developed in Python (OpenCV, NumPy, FastAPI, Pytest) for resource-constrained educational settings in East and West Africa. No commercial sales pitch will be included; I will publish a clean, standalone open-source Python repository containing the synthetic camera-degradation test harness, calibration evaluation script, and sample benchmark notebooks before the conference so attendees can reproduce all results locally.
```

### Speaker Bio (Short - 95 Words)
```text
Erioluwa Gideon Olowoyo is a Software Engineering undergraduate and Mastercard Foundation Scholar at African Leadership University (Kigali, Rwanda), where he serves as Vice President of the Mastercard Foundation Scholars Representative Council. He builds reliable computer vision and human-in-the-loop AI systems in Python for low-resource environments, including Score Ace (a hybrid paper-exam assessment platform) and L-Guard (an AI and IoT vehicle crash-detection startup awarded Top Launch Startup at the 2026 Microsoft Imagine Cup). His work focuses on deterministic vision pipelines, empirical AI evaluation, and practical systems that keep humans in control of high-stakes decisions.
```

---

## 3. Financial Aid Application Draft (`https://pycon.de/financial-aid/`)

* **Apply Date:** **Immediately after submitting Pretalx CFP** (must be before **December 27, 2026 at 23:59 CET**).
* **Grant Tier:** **`Intercontinental Travel Grant`** (up to **EUR 650** flight reimbursement + complimentary on-site ticket + **pre-booked shared hotel accommodation** - choose the **pre-booked hotel option** so PyCon DE supplies official hotel confirmation for your Schengen visa!).
* **Why I Need Financial Aid & Community Impact Draft (Copy-Paste):**
```text
I am a second-year undergraduate Software Engineering student and Mastercard Foundation Scholar studying at African Leadership University in Kigali, Rwanda (originally from Nigeria). As a full-time undergraduate student without an employer travel budget, covering intercontinental airfare from Kigali to Germany, Schengen visa processing, and hotel accommodation out of pocket is financially impossible.

I have submitted an applied Python engineering talk ("Never Guess Silently: Hybrid OpenCV and Few-Shot VLM Grading Pipelines in Python") sharing practical computer vision testing patterns and human-in-the-loop VLM calibration methods built for low-resource classrooms in Africa. Attending PyCon DE & PyData 2027 would be my first major European Python conference, allowing me to share open-source tooling from an African engineering perspective, contribute during the community sprints, and bring technical workshops back to our student engineering community at ALU in Kigali.

With PyCon DE's Intercontinental Travel Grant (up to EUR 650 airfare support, complimentary ticket, and pre-booked shared hotel accommodation), I will bridge any remaining airfare and Schengen visa expenses through my university's Experiential Learning Fund upon talk acceptance.
```

---

## 4. Visa & Budget Reality Check (Kigali `KGL` -> Frankfurt `FRA` -> Heidelberg)

> [!WARNING]
> **Critical German Schengen Visa Routing From Kigali:** Short-stay Schengen C-visas for Germany from Rwanda are processed via TLScontact / the **Belgian Embassy in Nairobi** (standard processing **15 to 45 calendar days**). Do **not** wait until late February to start visa prep!
> * If Financial Aid confirms around **Jan 20** and CFP confirms **Feb 10**, you have **13 days** before the **Feb 23, 2027** 8-week ALU ELF cutoff.
> * **Cost Math:** Flight KGL-FRA ($850 - $1,150) + DB rail FRA-Heidelberg ($60) + Schengen visa/routing ($150 - $300) + meals ($180) = **~$1,240 - $1,690**, minus **EUR 650 (~$700)** PyCon DE grant + **$0 hotel** + **$0 ticket** = **~$540 to $990 net**!
> * **Strategic ELF Reminder:** You only get **ONE lifetime ALU ELF grant**. If you win PyCon DE + Intercontinental Grant AND also want to save ELF for **ITiCSE 2027 Glasgow**, check if $540-$990 can be covered via C4E/personal/co-funding, OR decide in February between Heidelberg and Glasgow!
