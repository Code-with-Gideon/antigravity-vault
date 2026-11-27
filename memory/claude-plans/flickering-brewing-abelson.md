# Plan: Convert SkillNet Africa proposal to academic-standard prose while keeping human voice

## Context

The user is finalising a group software-engineering proposal (Group 15, SkillNet Africa) due tonight. Across this conversation we've already:

1. Replaced the empty hypothesis section and fixed the missing "no" in the problem statement.
2. Rewritten the document in a human, layman voice to remove the AI-generated feel.
3. Stripped fabricated statistics and replaced them with cited data from UN Africa Renewal (2024), ITU (2024), UNESCO (2024), and ILO (2024).
4. Already converted the Problem Statement into a single ~200-word academic paragraph.

The user now wants the **entire** document brought to academic standard (cohesive paragraphs, formal register) **without losing the human, blog-style voice** that distinguishes it from AI output. Two sections still read as informal blog-style: the Mission and the Hypothesis. The Appendix A figure captions are also slightly too casual. The structural pieces (table, citations, references, diagram list) are already correct.

The intended outcome: a single document that a facilitator would accept as academically sound but that doesn't read like ChatGPT wrote it.

## File to modify

- `C:\Users\HP\Downloads\PLD-Assignment_Group15_FINAL.md` — the only file being changed.

## Changes by section

### 1. Mission ("Description of the concept of our Mission") — lines 22-32

**Current state:** five short fragmented paragraphs with very casual openers ("Our mission is simple.", "Right now,...", "SkillNet Africa is our attempt at putting all of that into one place").

**Change to:** two flowing academic paragraphs.

- **Paragraph 1**: state the mission as a formal mission statement (one cohesive sentence), then describe what SkillNet Africa is in one or two sentences. Keep the offline-first emphasis. Drop the "we want", "our attempt at", "putting all of that" phrasing.
- **Paragraph 2**: explain relevance to Africa using the cited youth-population stat (UN Africa Renewal, 2024). Move from generic ("a lot of edtech platforms...") to specific ("existing edtech platforms typically assume stable connectivity, English-only content, and personal smartphones"). End with the design principle (assume bad connection, shared device, missing lab equipment).

**Voice preservation tactics:** keep contractions where natural ("don't fit the reality"), keep at least one concrete observation ("watched friends drop out when their data ran out") inside one of the academic sentences. Avoid em dashes. Avoid "moreover", "furthermore", "leverage", "robust", "comprehensive".

### 2. Hypothesis — lines 42-56

**Current state:** casual section header ("What we think will happen..."), informal phrase ("That's the whole bet."), five bullet points, casual closer ("We won't really know if it's working until we measure it").

**Change to:** two academic paragraphs in flowing prose. No bullets.

- **Paragraph 1**: state the hypothesis as a single formal claim ("We hypothesize that providing under-resourced African learners with an offline-first platform integrating skills training, AI-assisted assessment, donor-funded scholarships, and verified internship matching will measurably improve...within twelve months of deployment"). Then expand on the five anticipated outcomes — but as connected sentences in a paragraph, not bullets. Each outcome gets its own sentence: completion rate up, educator workload down, donor conversion faster, employer preference higher, network effect compounds.
- **Paragraph 2**: validation plan. State the pilot metrics in prose: active learner count, percentage reaching the "Trained" state, donor conversion rate, employer acceptance rate, three-month retention of placed students.

**Voice preservation tactics:** keep one "we anticipate" rather than only "the team predicts" (first person is allowed in academic proposal writing). Keep one or two concrete phrases like "the connectivity barrier that drives most rural learners to drop out" to keep texture. Avoid corporate filler.

### 3. Appendix A figure captions — lines 79-131

**Current state:** captions open with informal phrases ("This one is about how the data is laid out", "This is the bird's-eye view of the whole system", "This shows the four people who actually use SkillNet Africa").

**Change to:** caption sentences that open formally ("The class diagram models the offline-first data layer of SkillNet Africa.", "The component diagram presents the overall system architecture in layered form.") but keep the body sentences readable and concrete. Captions stay one short paragraph each. No need for full academic restructuring — just polish the opening sentence and remove the most casual phrasing.

**Voice preservation tactics:** keep specifics about the diagram (named classes, named states, named flows). These give the captions texture. Don't replace them with generic UML terminology.

### 4. Sections left unchanged

- **Header block** (lines 1-4): correct as is.
- **Group Members & Contributions table** (lines 11-18): correct as is.
- **Problem Statement** (line 38): already academic. No change.
- **Diagrams Overview** (lines 60-69): numbered enumeration of diagrams is appropriate as a list. No change beyond minor tightening if needed.
- **Appendix A intro line** (line 75): keep.
- **References** (lines 135-145): APA format, already correct.

## Style rules applied throughout

- No em dashes (replace with commas, semicolons, or periods).
- No "moreover", "furthermore", "additionally", "delve", "leverage", "robust", "comprehensive", "underscore", "navigate the landscape".
- No tricolons where every item is the same length.
- Vary sentence length: mix 8-word sentences with 25-word sentences.
- Contractions allowed where they flow naturally.
- Active voice preferred.
- First person plural ("we hypothesize", "we anticipate") is acceptable for a proposal.
- Each citation goes inline in `(Author, Year)` form and the reference list at the bottom stays APA.

## Verification

After the edits:

1. Read the file end-to-end and check that each section is a cohesive argument rather than fragments.
2. Search the file for em dashes (`—`), "moreover", "furthermore", "leverage", "delve" — there should be none.
3. Confirm all four citations (UN Africa Renewal 2024, ITU 2024, UNESCO 2024, UNESCO GEM Report 2024, ILO 2024) still appear inline and in the References section.
4. Read the Mission and Hypothesis aloud (mentally) — both should sound like a thoughtful student wrote them, not a corporate report and not an AI.
5. Confirm the doc is still under ~1,200 words excluding the references and figure captions — appropriate length for a one-week formative.

## What I will not do

- Will not touch the diagrams themselves (those are member-owned images).
- Will not convert to .docx in this plan — the user previously interrupted that action. If they want the conversion after the rewrite, that is a separate step.
- Will not add new citations or new stats. Only what we already have.
