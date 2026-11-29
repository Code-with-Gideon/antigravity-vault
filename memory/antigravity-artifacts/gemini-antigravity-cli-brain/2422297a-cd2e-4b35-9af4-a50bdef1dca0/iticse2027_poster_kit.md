# ITiCSE 2027 Poster Submission & MCF ELF Execution Kit

**Target Venue:** 32nd Annual ACM Conference on Innovation and Technology in Computer Science Education (ITiCSE 2027), University of Glasgow, Scotland, UK (**July 12 - 14, 2027**)  
**Submission Track:** Posters (2-page extended abstract in two-column ACM `sigconf` format; **NOT anonymous**)  
**Hard Deadlines:**
* **ITiCSE Poster Deadline:** **Monday, March 15, 2027 (23:59 AoE / UTC-12)**
* **ITiCSE Author Notification:** **Monday, April 12, 2027**
* **ALU MCF ELF 8-Week Cutoff:** **Monday, May 17, 2027** (35-day execution window after notification)

---

## 1. Five Critical Rejection Traps Caught Before You Submit

> [!CAUTION]
> **Trap 1: The Out-of-Scope Rejection (No General EdTech or Startup Pitching)**
> The live ITiCSE 2027 Call for Participation explicitly warns: *"Submissions to ITiCSE address aspects of **computing education**, that is, the education of students who are studying computing. ITiCSE generally does not accept papers about applications of computing technology in education generally..."*
> Do **not** paste your Zecathon pitch deck (Biology SS2, WASSCE market size, ARR, or B2B pricing). Your submission MUST stay anchored strictly in **paper-based computing education assessment** (CS1/CS2 programming, code tracing, binary logic, algorithms, and SQL exams).

> [!CAUTION]
> **Trap 2: The Ethics / Human Participants Landmine**
> Do **not** mention *"15+ teachers in pilot / 250+ scripts graded"* from your startup beta unless you have formal **ALU Ethics / IRB approval** documenting informed consent for research publication. ACM requires documentary proof of ethics approval upon request for any human-subjects data.
> * **Clean Zero-Risk Option (Used in Current Draft):** Select **"This work does not directly involve human participants"** on EasyChair and report your real, reproducible **100-sheet synthetic camera-degradation benchmark (`out/golden_report.json`)** plus author-generated physical A4 CS benchmark scripts.
> * **Stronger Upgrade Option (Before March 15):** Partner with an ALU BSE/CS lecturer in December 2026 to get formal ALU ethics approval for a January-February 2027 CS1/CS2 paper-exam study, then switch EasyChair to Option 1 and add your lecturer as co-author.

> [!WARNING]
> **Trap 3: Strict Two-Column ACM `sigconf` Format (Desk Rejection Risk)**
> ITiCSE 2027 is **NOT** using ACM's single-column workflow. Submitting a generic Word file or single-column PDF risks immediate desk rejection. Compile the included LaTeX file (`iticse2027_poster.tex` + `references.bib`) inside the official Overleaf ACM `sigconf` template (`\documentclass[sigconf]{acmart}`) and verify the final PDF is **2 pages maximum**.

> [!WARNING]
> **Trap 4: Check Your EasyChair Email & Lock In the 100% Rwanda APC Waiver**
> 1. Your EasyChair screenshot currently shows `olowoyoerioluwa@gmail.com` (while your earlier Google Meet notes showed `erioluwaolowoyo@gmail.com`). Verify there is no typo! Even better: change your EasyChair email to **`e.olowoyo@alustudent.com`**.
> 2. Starting in 2026, ACM charges **$500 to $750 APC** for non-ACM-Open institutions. However, **Rwanda qualifies for a 100% ACM Open APC Waiver via Research4Life** for academic institutions in Rwanda. Using your `@alustudent.com` institutional email makes verifying the waiver via `apcwaivers@acm.org` straightforward upon acceptance.

> [!IMPORTANT]
> **Trap 5: Do NOT Submit an Incomplete Draft Today**
> ITiCSE reviews submissions "as is" with no rebuttal round, and EasyChair lets you edit details and replace the PDF up until **March 15, 2027**. Today is **November 27, 2026** (15 weeks left). Use December through February to run the two empirical benchmarks in Section 5 so your March 15 PDF is bulletproof.

---

## 2. Exact EasyChair Form Copy-Paste Sheet (`New Submission for ITiCSE 2027 (Posters)`)

Fill each EasyChair box exactly as shown below:

### Author 1
* **First name:** `Erioluwa`
* **Last name:** `Olowoyo`
* **Email:** `e.olowoyo@alustudent.com` *(recommended over personal Gmail for ALU/ACM Research4Life waiver verification; verify mailbox access and spam filter)*
* **Country/region:** `Rwanda`
* **Affiliation:** `African Leadership University`
* **Corresponding author:** Checked (`[x]`)
* *(Optional strong boost: If an ALU CS/BSE faculty supervisor co-leads a Jan-Feb CS1 benchmark or IRB pilot with you, add them as Author 2.)*

### Title (Plain Text, No HTML)
```text
Never-Guess Hybrid Assessment for Paper-Based Computing Exams in Resource-Constrained Classrooms
```

### Abstract (Updated With Live VLM Calibration Results - Strict Exact Match With LaTeX PDF)
> [!NOTE]
> Per the Call for Posters, the abstract in the EasyChair box and the abstract inside your uploaded 2-page PDF **must be word-for-word identical** and **must not exceed 250 words**. Remember to update the EasyChair Abstract box when replacing Submission #19's PDF.

```text
Paper-based examinations remain central to computing education across resource-constrained regions and are returning to large introductory programming courses worldwide to preserve assessment integrity in the era of generative AI. Yet grading hundreds of paper multiple-choice sheets and handwritten code-tracing or algorithm scripts by hand creates heavy instructor workload and delays topic-level diagnostic feedback. Commercial cloud grading platforms often assume flatbed scanners, steady broadband, or institutional budgets unavailable to many schools, while naive vision-language model (VLM) graders risk silently hallucinating student scores. This poster presents Score Ace, a smartphone-first hybrid assessment system for paper-based computing exams. The system unifies two pipelines under one topic-analytics schema: (1) a deterministic OpenCV optical mark recognition (OMR) engine using ArUco rectification, ring-relative illumination cancellation, per-sheet median ink calibration, and a never-guess margin that isolates ambiguous bubbles as cropped review strips; and (2) a two-step VLM rubric engine for handwritten computing responses calibrated by in-context few-shot teacher overrides. On a 100-sheet synthetic camera-degradation OMR benchmark (1,900 judged rows), Score Ace recorded zero silent errors while isolating 50 degraded rows for review. On a 20-script synthetic CS1 rubric benchmark (Python loop tracing, binary conversion, Boolean logic), four teacher-override examples improved quadratic weighted kappa from 0.935 to 0.968, reduced MAE from 0.60 to 0.40 points, raised within-one-mark agreement from 80.0% to 95.0%, and caught both off-topic and blank scripts.
```

### Keywords (One Per Line, Minimum 3)
```text
computing education assessment
paper-based exams
optical mark recognition
vision-language models
human-in-the-loop grading
```

### Other Information and Files
* **ACM Authorship Policy Box:** Leave blank (assuming this is your first scholarly submission describing Score Ace; do not simultaneously submit this exact work to another ACM/IEEE conference).
* **Research involving human participants / subjects:**
  * *If submitting current benchmark-only draft (or author-filled physical paper benchmark):* Select **`This work does not directly involve human participants.`**
  * **Human participants - more detail box:**
    ```text
    This work-in-progress poster reports system architecture and automated evaluation using a synthetic camera-degradation test harness and author-generated mock computing exam templates. No student grades, student personal data, or human-subjects survey responses are included. Planned future classroom evaluation at African Leadership University will be conducted only after formal institutional ethics approval.
    ```
  * *(Switch to Option 1 ONLY if you obtain written ALU Ethics/IRB approval before March 15, 2027 and list the approving entity, protocol number, and approval date here.)*
* **Volunteering as Reviewer:** Leave **blank** (as a 2nd-year undergraduate, you are not expected to serve on the ITiCSE PC review pool).
* **Poster Abstract PDF Upload:** Upload your compiled 2-page PDF from Overleaf (`<= 2 pages`).

---

## 3. How to Compile the 2-Page ACM `sigconf` PDF on Overleaf (10 Minutes)

Your kit includes two verified, ready-to-compile LaTeX files:
* `iticse2027_kit/iticse2027_poster.tex`
* `iticse2027_kit/references.bib`

**Steps:**
1. Open Overleaf's official ACM template linked directly by ITiCSE 2027:  
   `https://www.overleaf.com/latex/templates/acm-conference-proceedings-new-master-template/pnrfvrrdbfwt`
2. Click **Open as Template** (free Overleaf account works fine).
3. Upload or paste `iticse2027_poster.tex` as your main `.tex` file and upload `references.bib` alongside it.
4. Click **Recompile** and verify three hard checks before downloading the PDF:
   * Layout is **two-column** (`\documentclass[sigconf]{acmart}`).
   * Total page count is **strictly 2 pages** (if references spill 2-3 lines onto page 3, tighten 2 sentences in Section 4).
   * No draft watermark overlaps the text, and your name/affiliation (`African Leadership University, Kigali, Rwanda`) appear cleanly on page 1.

---

## 4. ALU MCF Experiential Learning Fund (ELF) Application Drafts

Save these drafts for submission immediately after **April 12, 2027** acceptance (and strictly before the **May 17, 2027** 8-week cutoff).

### Google Form Metadata Selections
* **Program:** `BSE`
* **Intake:** `January 2025`
* **Campus:** `ALU-Rwanda`
* **Type of Program:** `Presenting at a conference (ie academic paper/poster, panel presenter etc)` *(Bucket 1 - High Approval Track; DO NOT select "Other")*
* **Link to program:** `https://iticse.acm.org/2027/`
* **Confirmation of Acceptance:** Upload official EasyChair/ITiCSE 2027 Poster Acceptance Email PDF (received April 12, 2027) + conference program page once listed.
* **Proposed Budget:** Upload `iticse2027_kit/ELF_ITiCSE2027_Budget.csv` (save as `.xlsx` or Google Sheet if desired; well under 10 MB limit).

### Draft: Proposed Activity (1 Paragraph)
```text
I have been accepted to present a peer-reviewed two-page poster at the 32nd Annual ACM Conference on Innovation and Technology in Computer Science Education (ITiCSE 2027), hosted by the University of Glasgow, Scotland, from July 12 to 14, 2027. Sponsored by ACM SIGCSE, ITiCSE is one of the premier international venues for computing education research and engineering tools. My accepted poster presents Score Ace, a smartphone-first hybrid assessment system I engineered for paper-based computing exams that pairs a deterministic, zero-silent-error OpenCV optical mark recognition engine with a few-shot teacher-calibrated vision-language model rubric grader. As an in-person presenter, I will deliver the live poster demonstration, discuss our synthetic and physical paper evaluation benchmarks with international CS faculty, attend technical sessions on AI in computing assessment, and gather peer feedback to strengthen our classroom deployment roadmap in Rwanda and Nigeria.
```

### Draft: Motivation (1 Paragraph)
```text
As a Bachelor of Software Engineering (BSE) scholar (January 2025 intake) whose ALU mission focuses on expanding scalable, high-integrity educational technology across African classrooms, presenting at ITiCSE 2027 connects my coursework directly to global computing education research. In resource-constrained African schools and large introductory programming courses alike, paper-based exams remain essential yet create severe grading bottlenecks that deprive students of timely diagnostic feedback. Building and defending Score Ace's computer vision and LLM rubric pipeline before ACM SIGCSE researchers directly advances my software engineering mastery in applied AI, testing harnesses, and human-in-the-loop system design. Beyond technical validation, representing ALU-Rwanda on an international ACM stage equips me with rigorous evaluation methodologies and faculty collaborations to scale reliable assessment infrastructure across the continent and share actionable insights back with the ALU Scholars community.
```

---

## 5. Your 15-Week Execution Roadmap (Nov 27, 2026 to July 12, 2027)

Do not sit idle until March 14. Execute these milestones in order:

| Window | Milestone | Concrete Action |
| :--- | :--- | :--- |
| **Nov 28 - Dec 10, 2026** | **Test Compile & Faculty Outreach** | Compile `iticse2027_poster.tex` on Overleaf to confirm 2-page layout. Approach 1 ALU BSE/CS faculty member to review the paper and discuss either co-authorship or a Jan-Feb CS1 benchmark. Confirm clean Council/academic standing. |
| **Dec 15, 2026 - Jan 31, 2027** | **Run Physical Paper CS Benchmark** | Execute your own protocol in `grader/golden/README.md`: print 50-100 A4 + photocopied CS1 OMR sheets, hand-fill with pens/pencils/erasures/double marks, shoot on 2 budget Android phones in classroom light, run `test_real.py`, and add real physical numbers to Table 1. |
| **Feb 1 - Feb 28, 2027** | **Run Handwritten CS1 VLM Calibration Test** | Create 20-30 mock handwritten CS1 answers (Python loop tracing, binary conversion, SQL queries) graded against a strict rubric. Measure VLM score accuracy zero-shot vs. after 3-5 teacher overrides (MAE / agreement) and add a compact Section 3.2 result! |
| **Mar 1 - Mar 12, 2027** | **Final Polish & Submission** | Lock final 2-page PDF in Overleaf, verify EasyChair abstract matches PDF word-for-word, double-check `e.olowoyo@alustudent.com`, and submit **3 days early** (by March 12; hard deadline **March 15, 23:59 AoE**). |
| **Apr 12, 2027** | **Acceptance Notification** | Receive ITiCSE 2027 decision. Immediately email `apcwaivers@acm.org` to activate the **100% Rwanda Research4Life APC Waiver**. |
| **Apr 13 - Apr 20, 2027** | **UK Visa + Co-Funding Launch** | Book UK Standard Visitor Visa biometrics at VFS Global Kigali (~15 working days). Apply for ACM SIGCSE Student Membership + check **Henry Walker Travel Grant** window for co-funding. |
| **By May 10 - May 17, 2027** | **Submit ALU MCF ELF Form** | Submit ELF Google Form with acceptance letter, UK visa approval/confirmation, and `ELF_ITiCSE2027_Budget.csv` strictly ahead of the **May 17 (8-week)** cutoff. |
| **July 12 - 14, 2027** | **Present in Glasgow + Post-Report** | Present poster at University of Glasgow. Keep all receipts and photos for mandatory GLE financial reconciliation and post-activity reflection report. |
