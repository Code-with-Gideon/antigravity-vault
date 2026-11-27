# Score-Ace Teacher Portal — Phase 2 Master Plan

## 1. Executive Summary & Root Cause Analysis

Based on your direct feedback, we have identified the root causes across the 4 modules:

| Module | Issue Observed | Root Cause | Permanent Resolution |
| :--- | :--- | :--- | :--- |
| **Support Chatbot** | Messages disappear after a few seconds; bubbles show `[Quick Help]`; raw emails are visible. | 1. `handleSelectQuickFaq` only added optimistic messages locally, but polling `/support/history` from backend overwrote state because the instant answer wasn't saved to the DB.<br>2. Frontend prepended `[Quick Help]` when sending to `/support/chat`.<br>3. `info@scoreace.org` was hardcoded in header, body, and footer. | 1. Backend `/support/chat` now handles predefined FAQ IDs: it commits both the teacher question AND the AI answer directly to the database so polling preserves them permanently.<br>2. Remove `[Quick Help]` prefix completely.<br>3. Remove raw emails from UI; replace with clean "Score-Ace Support Desk" status. Redesign with Formilla-style interactive pills. |
| **Tutorials** | Text is too dense, academic, and boring to read. | Dense blocks of rules and paragraphs without progressive disclosure. | Gamify like the new Signup flow: 4-step interactive cards (Step 1 to 4) with a live progress bar (25% -> 100%), visual DO/DON'T image cards, punchy 2-sentence classroom rules, and a celebratory "Ready to Grade" badge. |
| **Study Sets** | Hardcoded calculus questions appeared even for non-math teachers; newly generated sets vanish when leaving the tab; terminology is too complex. | 1. `StudySets.jsx` had hardcoded state with calculus differentiation questions.<br>2. State was in transient React `useState`, not synced with `localStorage` or assessment data.<br>3. Silicon Valley jargon ("Targeted Remediation Pack", "Diagnostic Formative Quiz"). | 1. Remove hardcoded calculus completely.<br>2. Ground questions strictly in the **current assessment's actual questions and rubric**.<br>3. Persist sets in `localStorage` keyed by `scoreace_studysets_${assessmentId}` so they never disappear on reload or tab switch.<br>4. Rebrand terms to: *"Class Corrections & Revision Questions"*, *"Chalkboard Practice Drill"*. |
| **Insights & Overview** | Topic breakdown and dashboard cards felt static; AI analysis sounded like Silicon Valley fluff instead of a real school supervisor. | 1. `Overview.jsx` iterated over `scan.ai_feedback` as an object instead of array of questions/topics, causing NaN and static fallbacks.<br>2. `grading_engine.py` prompt instructed Gemini as a "curriculum designer" using academic jargon. | 1. Fix feedback parser in `Overview.jsx` to accurately calculate weakest and strongest topics with real percentages.<br>2. Rewrite Gemini intervention prompt to embody a **strict, direct Nigerian Secondary School HOD / VP Academics**: no big grammar, blunt instructions on chalkboard examples, checking notebooks, and correcting errors tomorrow morning.<br>3. Link Overview cards directly to Class Corrections and Insights. |

---

## 2. Staged Implementation Architecture

### Phase 2A: Formilla-Style Support Chatbot & Bug Fixes
- **Files Modified:**
  - [`portal/src/components/ui/SupportWidget.jsx`](file:///C:/Users/HP/score-ace/portal/src/components/ui/SupportWidget.jsx)
  - [`backend/main.py`](file:///C:/Users/HP/score-ace/backend/main.py)
- **UI Design (Formilla Reference):**
  - Bot Avatar with green "Online" pulse dot.
  - Greeting speech bubble: *"Hello! What can I help you resolve right now?"*
  - Wrapped interactive button pills (horizontal chip wrap with smooth hover lift):
    - `📸 How to snap clear script photos`
    - `✏️ How to adjust a student's marks`
    - `⚠️ What 'Needs Review' means`
    - `💳 Request more grading credits`
  - Clicking any pill:
    - Sends clean text (no `[Quick Help]`).
    - Backend creates user question AND saves the official instant solution into `models.SupportMessage` in the database.
    - Polling preserves both messages forever.
  - UI hides all raw email strings (`info@scoreace.org`, `olowoyoerioluwa@gmail.com`). Background email dispatch continues silently in Python.

### Phase 2B: Gamified Interactive Tutorials
- **Files Modified:**
  - [`portal/src/pages/Teacher/Tutorials.jsx`](file:///C:/Users/HP/score-ace/portal/src/pages/Teacher/Tutorials.jsx)
- **Gamified Stepper Design:**
  - Progress tracker at top: `Step 1 of 4: Photo Rules` -> `Step 2 of 4: Setting Rubrics` -> `Step 3 of 4: Score Overrides` -> `Step 4 of 4: Class Corrections`.
  - Step progress bar smoothly animates from 25% to 100%.
  - Side-by-side Do/Don't visual comparison cards with green checkmarks and red caution icons.
  - Plain, punchy teacher instructions (max 2 sentences per point).
  - Navigation controls: `< Back`, `Next Step >`, and on Step 4: `🎉 You're Ready to Grade! [Go to Overview]`.

### Phase 2C: Assessment-Grounded, Persistent Study Sets ("Class Corrections")
- **Files Modified:**
  - [`portal/src/pages/Teacher/StudySets.jsx`](file:///C:/Users/HP/score-ace/portal/src/pages/Teacher/StudySets.jsx)
- **Language & Flow:**
  - Rebrand all copy: "Adaptive Remediation" -> **"Class Corrections & Revision Questions"**.
  - Dynamic generation:
    - Reads the active assessment's questions, rubric, and student weak areas.
    - If the subject is English, questions are English; if Chemistry, questions are Chemistry. No hardcoded calculus!
    - If no questions or scans exist yet, displays a helpful empty state: *"No graded exam questions found yet for [Assessment Name]. Upload scripts first to generate targeted chalkboard corrections."*
  - Persistence:
    - Saved to `localStorage` under `scoreace_studysets_${assessmentId}` immediately upon creation or edit.
    - Survives page reload, tab switching, and browser restart.

### Phase 2D: Overview & Insights (Strict HOD Supervisor Tone)
- **Files Modified:**
  - [`portal/src/pages/Teacher/Insights.jsx`](file:///C:/Users/HP/score-ace/portal/src/pages/Teacher/Insights.jsx)
  - [`portal/src/pages/Teacher/Overview.jsx`](file:///C:/Users/HP/score-ace/portal/src/pages/Teacher/Overview.jsx)
  - [`backend/grading_engine.py`](file:///C:/Users/HP/score-ace/backend/grading_engine.py)
- **Strict Supervisor Tone Specification:**
  - Tone: Direct, no sugarcoating, practical, Nigerian school realities.
  - Example Output:
    > *"Mr./Mrs. Teacher, your students completely failed Question 2 (41% average). The problem is not intelligence; they are rushing and skipping the minus sign in the formula. Do not move to the next chapter. Tomorrow morning, write 3 examples on the chalkboard and call 3 weak students to solve them in front of the class. Inspect their notebooks before dismissal."*
  - Overview cards:
    - Fix array parsing bug so real worst and best topics display with exact percentages.
    - "Study Set" button renamed to *"Generate Revision Sheet"*, routing to Study Sets with the weak topic pre-selected.
    - "View Details" button routes directly to Insights.

---

## 3. Verification & Safety Protocol
1. Keep the Vite server and FastAPI backend running without downtime.
2. Confirm each file change individually with sandbox verification and `npm run build` in `portal/`.
3. Do NOT modify the sealed CSV export code.
