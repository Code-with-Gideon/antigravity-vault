# Teacher Portal Enhancement & Architecture Blueprint

## Executive Summary
This blueprint details the architectural plan to elevate the **Score-Ace Teacher Portal** from a transactional tool to an institutional-grade grading cockpit. It addresses four interconnected requirements:
1. **Intelligent CSV Export & Action Feedback:** Clear feedback toasts on empty/disabled states and a modal with row/column filtering.
2. **Unlocking Insights & Study Sets:** Removing fake lock overlays and wiring real exam performance heatmaps and automated remediation sets.
3. **Teacher Visual Tutorial Guide:** A dedicated interactive guide page addressing real classroom constraints (phone angles, lighting, rubric definition, score overrides).
4. **Instant Support Assistant & Dual-Email Escalation:** An automated self-service bot with quick-answer chips and instant notification dispatch to `info@scoreace.org` and `olowoyoerioluwa@gmail.com`.

---

## 1. Export CSV: Action Feedback & Multi-Criteria Filtering

### Problem Analysis
- Current behavior: If `recentScans.length === 0`, the Export CSV button is silently disabled. Teachers click it repeatedly, assuming an application crash.
- When scans do exist, the export dumps an unfiltered CSV without teacher-controlled criteria.

### Solution Architecture
1. **Toast Notification System:**
   - When a teacher clicks "Export CSV" with 0 graded scans, a non-blocking toast surfaces:
     > *"No graded exam scans found for this assessment. Upload and grade scripts first to generate exportable records."*
2. **Advanced Export Modal (`ExportModal.jsx`):**
   - **Row Filtering:**
     - **Status Filter:** All Scans | Only Graded | Only Needs Review
     - **Score Threshold Filter:** All Scores | Below Pass Mark (<50%) | Top Performers (>=70%)
     - **Search / Student Filter:** Export matching search query or all.
   - **Column Selection:**
     - Student Name, Assessment Name, Final Score, Total Points, Percentage, Review Status, Scan Timestamp, Teacher Comment, Script URL.
   - **Live Preview Badge:** Displays *"Exporting X of Y records based on your filters"* before downloading.

---

## 2. Unlocking & Completing Insights & Adaptive Study Sets

### A. Teacher Insights (`Insights.jsx`)
- **Current State:** Blocked by a synthetic "Dual-Track V2 Locked" modal overlay.
- **Backend Reality:** FastAPI already features `/assessments/{id}/insights` and `/assessments/{id}/generate-intervention`.
- **Planned Refactor:**
  - Remove all fake lock overlays.
  - Implement a graceful empty state when no scans exist:
    - Illustrated guide on how topic analytics are calculated from handwritten rubrics.
  - When scans exist:
    - **Topic Mastery Breakdown:** Interactive horizontal topic progress bars color-coded by mastery (Green >= 80%, Amber 60-79%, Red < 60%).
    - **Class Grade Distribution:** Percentile and average score metrics.
    - **AI Remediation Intervention:** Live trigger to generate targeted pedagogical instructions for the next class.

### B. Adaptive Study Sets (`StudySets.jsx`)
- **Current State:** Blocked by a synthetic "AI Study Sets Locked" modal overlay.
- **Planned Refactor:**
  - Remove the lock overlay.
  - Connect to the assessment's weak topics:
    - **Remediation Worksheets:** Generates practice questions targeting topics where class average dropped below 60%.
    - **Revision Flashcards / Quick Reference:** Key concepts and common handwritten exam pitfalls detected by the AI.
    - **Print / Export Option:** Printable worksheet format ready for classroom distribution.

---

## 3. Dedicated Teacher Tutorial & Quick-Start Guide

### Placement
- Positioned in the Teacher Sidebar navigation directly below **Study Sets**:
  - `Overview` -> `Archive` -> `Insights` -> `Study Sets` -> **`Tutorials`** -> `Settings`.
- Route: `/teacher/tutorials`.

### Content Architecture (The 4 Classroom Pillars)
```
[1. Script Photography] -> [2. Rubrics & Keys] -> [3. AI Review & Overrides] -> [4. Reporting & Sharing]
```
1. **Pillar 1: Capturing Clear Phone Scans:**
   - Visual "Do's and Don'ts" (Natural light vs flash glare, flat birds-eye angle vs tilted perspective, full page boundaries).
2. **Pillar 2: Creating Effective Marking Rubrics:**
   - How Score-Ace marks step-by-step math/science vs essay questions.
   - How to use the OMR Bubble Sheet generator for 50-100 objective questions.
3. **Pillar 3: Reviewing & Overriding Marks:**
   - Understanding the "Needs Review" flag.
   - How to manually adjust scores and leave remarks that sync to the student audit trail.
4. **Pillar 4: Class Analytics & Reports:**
   - How to export CSVs for school administrative records and share digital report cards with parents.

---

## 4. Intelligent Teacher Support & Automated Help Bot

### Design Decision: Integration vs. Merging
> [!IMPORTANT]
> **Do NOT merge the Tutorial page and Support widget into a single screen.**
> A teacher grading at midnight needs instant support directly from the grading view without navigating away. The Support Widget must remain a floating interactive assistant across all screens, while the Tutorial serves as a comprehensive reference hub.

### Architecture of the Support Assistant
1. **Self-Service Instant FAQ Chips (Zero Wait Time):**
   - Clickable chips inside the chat widget for top recurring issues:
     - ❓ *"Why does my scan say 'Needs Review'?"*
     - 📸 *"How do I improve scan accuracy?"*
     - ✏️ *"How do I edit or override a student's score?"*
     - 💳 *"How do I get more grading credits?"*
   - Clicking any chip renders an immediate, formatted solution with clear step-by-step guidance.
2. **Escalated Message Dispatch (Instant Human Alert):**
   - When a teacher submits a custom message or question:
     - Stored in the SQLite database under `SupportTicket` and `SupportMessage`.
     - Backend triggers an automated alert email dispatched to:
       - **Primary:** `info@scoreace.org`
       - **CC:** `olowoyoerioluwa@gmail.com`
     - Email payload contains teacher's name, email, school name, exact message content, and a direct link to the Super Admin Support console.

---

## Implementation Sequence
```mermaid
flowchart TD
    A["1. Export CSV Refactor"] --> B["2. Unlock Insights & StudySets"]
    B --> C["3. Build Tutorial Page & Nav"]
    C --> D["4. Upgrade Support Widget & Email Dispatch"]
    D --> E["5. Build Verification & End-to-End Test"]
```
