# ScoreAce Rwanda NCSA Data Protection Application Pack (`dpo.gov.rw`)

**Statutory Basis:** Law No. 058/2021 of 13/10/2021 Relating to the Protection of Personal Data and Privacy  
**Supervisory Authority:** National Cyber Security Authority (NCSA) - Data Protection and Privacy Office (`dpo.gov.rw`)  
**Submission Channels:** Online portal (`dpo.gov.rw`) and/or ZIP of signed PDFs emailed to `registration@dpo.gov.rw` and `dpp@ncsa.gov.rw`  
**Official Fee:** RWF 0 (Free) | **Statutory Review Time:** Up to 30 working days

---

## 0. Exact Filing Sequence (Do NOT Submit Out of Order)

1. **Prerequisite Check (Legal Entity):** Confirm you have a valid **RDB Certificate of Incorporation** (`org.rdb.rw`, ~24-48h online in Rwanda) OR a foreign Certificate of Incorporation (e.g., Nigeria CAC) paired with a signed **Local Representative Contract in Rwanda**.
2. **Stage 1 (Submit First - Mandatory Baseline):**
   - Click **Apply as a Data Controller** (covers ScoreAce's own teacher, principal, and admin user accounts, support chats, and billing logs).
   - Click **Apply as a Data Processor** (covers student exam scripts, scores, and gradebooks processed on behalf of client schools).
   - Attach: Completed NCSA Form(s) + **Documents 1, 2, 3, and 4 below** + RDB Certificate of Incorporation.
3. **Stage 2 (Submit Immediately After Receiving Stage 1 Registration Certificate - Article 50):**
   - Click **Authorization to Transfer Outside Rwanda** (covers transient API inference to Google Gemini commercial API and Resend transactional emails).
   - Click **Authorization to Store Outside Rwanda** (covers cloud database and exam file hosting outside Rwanda, e.g., Railway / Pantech, unless you provision a local Rwanda server for Rwandan school tenants).
   - Attach: Completed NCSA Stage 2 Form(s) + Stage 1 Certificate + **Documents 5 and 6 below** + Vendor DPAs (Google Cloud/Gemini DPA, Resend DPA, Hosting SLA).

> **Keep `BLOCKED_SIGNUP_COUNTRIES=RW` active on `api.scoreace.org` until Stage 1 and Stage 2 certificates are approved.**

---

## Document 1: Formal Cover Letter to the CEO of NCSA

```text
[YOUR LETTERHEAD / SCOREACE LOGO]
ScoreAce [Ltd / Technologies]
[INSERT KIGALI PHYSICAL ADDRESS, SECTOR, DISTRICT, KIGALI, RWANDA]
Email: info@scoreace.org | Phone: [INSERT OFFICIAL COMPANY PHONE]
Website: https://scoreace.org
Date: [INSERT DATE]

To:
The Chief Executive Officer,
National Cyber Security Authority (NCSA),
Data Protection and Privacy Office,
Kigali, Rwanda.

Dear Sir / Madam,

RE: APPLICATION FOR REGISTRATION AS A DATA CONTROLLER AND DATA PROCESSOR UNDER LAW NO. 058/2021

I write on behalf of ScoreAce [INSERT REGISTERED ENTITY NAME], a [Rwandan / foreign] educational technology company registered under Registration Number [INSERT RDB / COMPANY REG NUMBER], to formally apply for registration as both a Data Controller and a Data Processor pursuant to Law No. 058/2021 of 13/10/2021 relating to the protection of personal data and privacy.

ScoreAce provides an AI-assisted exam grading platform (https://app.scoreace.org) designed to help secondary school teachers and institutions mark handwritten theory scripts and objective (OMR) answer sheets against their own marking schemes while keeping educators in full review control.

In our operations:
1. We act as a Data Controller with respect to educator account registration records, school administrator profiles, billing records, and customer support communications.
2. We act as a Data Processor on behalf of subscribing educational institutions (Data Controllers) with respect to uploaded examination scripts, marking schemes, and assessment gradebooks.

To protect personal data proactively before opening public self-registration in Rwanda, ScoreAce has implemented technical access controls (including a regional registration gate) while completing full NCSA registration and cross-border authorization requirements.

Please find enclosed the following supporting documents:
1. Completed Data Controller and Data Processor Registration Form(s);
2. Certificate of Incorporation ([RDB / CAC + Local Representative Agreement]);
3. ScoreAce Company & Platform Profile;
4. Data Protection Officer (DPO) Designation Letter;
5. ScoreAce Privacy Policy, Internal Data Protection Policy, and Standard School Data Processing Addendum (DPA).

We remain available to provide any clarification or additional technical documentation your office may require during evaluation.

Yours faithfully,

_____________________________
[INSERT FULL NAME]
Co-Founder & Chief Executive Officer
ScoreAce
Email: info@scoreace.org
```

---

## Document 2: ScoreAce Business & Platform Profile

- **Legal Entity Name:** `[INSERT REGISTERED ENTITY NAME]`
- **Brand Name:** ScoreAce (`https://scoreace.org` | `https://app.scoreace.org`)
- **Company Registration / TIN:** `[INSERT RDB NUMBER / TIN]`
- **Physical Address:** `[INSERT KIGALI ADDRESS]`
- **Core Sector:** Educational Technology (EdTech) - Assessment & Grading Software for Schools and Teachers
- **Summary of Services:**
  - Teachers create classes, assessments, and marking schemes.
  - Teachers photograph handwritten theory scripts or printed OMR bubble sheets using a smartphone.
  - ScoreAce extracts answers, scores them against the teacher's rubric, flags ambiguous papers for mandatory human review, and allows full manual score overrides before CSV/Excel export.
  - ScoreAce generates targeted chalkboard revision sheets based on class-wide topic weaknesses.
- **Categories of Data Subjects:**
  - Educators and School Administrators (adults, 18+): Account details (name, work email, role, school affiliation, optional profile photo).
  - Students (often minors under 18, strictly under School Data Controller authority): Exam script images and scores. ScoreAce does **not** collect student emails, phone numbers, home addresses, or national IDs, and explicitly recommends pseudonymous Student IDs on exam papers.
- **Key Technical & Organizational Safeguards:**
  - HTTPS/TLS encryption in transit across all web and API traffic.
  - Bcrypt salted password hashing and short-lived JWT authentication with forced first-login password rotation for provisioned accounts.
  - Strict multi-tenant isolation (teachers can access only their own classes and assessments; cross-tenant access is blocked server-side and verified by automated security tests).
  - Immutable score-override audit logs, credit ledger tracking, and 6-digit email OTP verification on registration.
  - Self-service Permanent Account Deletion with PII scrubbing and 14-business-day institutional erasure SLA.

---

## Document 3: Data Protection Officer (DPO) Designation Letter

```text
[YOUR LETTERHEAD / SCOREACE LOGO]
Date: [INSERT DATE]

To: [INSERT DESIGNATED DPO FULL NAME]
National ID / Passport No.: [INSERT ID NUMBER]
Physical Address (Rwanda): [INSERT KIGALI ADDRESS]
Email: info@scoreace.org (or dpo@scoreace.org)
Phone: [INSERT RWANDA PHONE NUMBER]

RE: FORMAL DESIGNATION AS DATA PROTECTION OFFICER (DPO)

Dear [INSERT DPO NAME],

Pursuant to Law No. 058/2021 of 13/10/2021 relating to the protection of personal data and privacy, ScoreAce [INSERT REGISTERED ENTITY NAME] hereby formally designates you as its Data Protection Officer (DPO) effective [INSERT EFFECTIVE DATE].

In this capacity, you are authorized and entrusted with the following statutory responsibilities:
1. Acting as the primary point of contact between ScoreAce, the National Cyber Security Authority (NCSA) Data Protection and Privacy Office, and data subjects (educators, schools, parents, and students).
2. Monitoring internal compliance with Law No. 058/2021, our Data Protection Policy, and signed School Data Processing Agreements.
3. Advising management and engineering teams on Data Protection Impact Assessments (DPIAs), data minimization, retention schedules, and cross-border transfer safeguards.
4. Managing data subject access, rectification, portability, and erasure requests within statutory timelines.
5. Leading incident response and ensuring any personal data breach is reported to the NCSA within the mandatory forty-eight (48) hour statutory window.

You shall perform these duties independently and report directly to executive leadership on all data protection matters.

Signed for and on behalf of ScoreAce:

_____________________________                 _____________________________
[CEO FULL NAME]                               [DPO FULL NAME]
Co-Founder & CEO                              Accepted - Data Protection Officer
Date: [INSERT DATE]                           Date: [INSERT DATE]
```

---

## Document 4: Internal Data Protection Policy & Standard School DPA Summary

### A. Core Data Protection Principles Observed by ScoreAce
1. **Lawfulness & Transparency:** Educator data is processed under contract performance and explicit consent; student scripts are processed strictly under instructions from the subscribing school (Data Controller).
2. **Purpose Limitation & Zero AI Model Training:** Student exam scripts are used solely to generate grading breakdowns, review flags, and teacher revision sheets. ScoreAce never sells personal data, never runs student advertising, and never uses student scripts to train public AI models.
3. **Data Minimization (Children's Privacy):** No student accounts, phone numbers, or personal contact records are collected. Schools are instructed to use Student IDs instead of full names on scripts.
4. **Data Breach Response Protocol (48-Hour NCSA Rule):**
   - Hour 0-4: Engineering isolates affected service/credentials, preserves logs, and notifies the DPO.
   - Hour 4-24: DPO assesses scope, affected tenants, and mitigation actions.
   - Within 48 hours: DPO submits formal breach notification to NCSA (`dpo.gov.rw`) and notifies affected School Data Controllers.
5. **Retention & Disposal:** Active school records remain available for the active academic agreement. Upon account closure or written school request (`info@scoreace.org`), personal data and stored exam scans are permanently deleted within 14 business days (retaining only a non-reversible SHA-256 hash of closed emails for anti-abuse prevention).

### B. Standard School Data Processing Addendum (DPA) Commitments
- School = Data Controller; ScoreAce = Data Processor.
- ScoreAce processes student scripts only on documented school instructions via the ScoreAce platform.
- Sub-processors are disclosed transparently and bound by equivalent confidentiality and security obligations.
- ScoreAce assists the school with data subject requests (export, correction, deletion) and breach notification.

---

## Document 5: Stage 2 - Data Protection Impact Assessment (DPIA) (External Transfer & Storage)

*(Submit during Stage 2 after Stage 1 Registration Certificate is issued)*

### 1. Processing Activity Under Review
Automated AI grading of uploaded handwritten examination scripts and cloud hosting of application databases and uploaded exam images outside Rwanda.

### 2. Necessity & Proportionality
- **Why External AI Inference Is Necessary:** High-accuracy handwritten theory grading requires commercial Vision-Language Model APIs (Google Gemini API commercial paid tier) that are not physically hosted inside Rwanda today.
- **Why External Storage Applies (Unless Local Rwanda Node Is Provisioned):** Core cloud databases and persistent file storage run on managed infrastructure (Railway US/EU or Pantech Nigeria). *(Note: ScoreAce's modular Docker Compose + `storage.py` architecture allows deploying a dedicated Rwanda-hosted node in Kigali if required by NCSA for Rwandan public/private school data storage.)*

### 3. Risk Analysis & Mitigations

| Identified Risk | Likelihood / Impact (Before) | Concrete Technical & Legal Mitigation | Residual Risk |
| :--- | :--- | :--- | :--- |
| **Exposure of minor student identity in exam photos** | Medium / High | Platform requires zero student contact info; schools instructed to use Student IDs instead of full names; multi-tenant RBAC restricts access to owning teacher only. | Low |
| **AI provider reusing student scripts for public model training** | Low / High | Commercial paid Google Gemini API tier configured (data excluded from public training); transient processing only; zero permanent storage at Gemini. | Very Low |
| **Interception during cross-border transmission** | Low / High | Enforced HTTPS/TLS 1.2+ across portal, API, database connections, and external API calls. | Very Low |
| **Unauthorized access to stored database or exam uploads** | Medium / High | Private non-public database port, bcrypt password hashing, JWT expiry, rate limiting, audit logging, and planned signed URL access for scan files. | Low |
| **Data loss or failure to erase upon school exit** | Low / Medium | Automated daily backups, self-service account scrubbing, and 14-day full school erasure SLA. | Very Low |

---

## Document 6: Stage 2 - Data Flow Diagram (DFD) & Storage Architecture

```mermaid
flowchart LR
    Teacher["Teacher / School Admin (Rwanda)"] -->|"HTTPS / TLS 1.3 (Exam Photo + Rubric)"| Edge["ScoreAce Web Portal & API (HTTPS / JWT Auth)"]
    Edge -->|"Private Network / TLS"| DB["PostgreSQL Database (Users, Assessments, Scores, Audit Logs)"]
    Edge -->|"Private Volume / SigV4 TLS"| Files["Persistent Scan Storage (Uploaded Exam Pages & OMR Crops)"]
    Edge -->|"HTTPS / TLS (Transient Image + Rubric Only, No Training)"| Gemini["Google Gemini Commercial API (External Transfer)"]
    Gemini -->|"Structured JSON Score + Feedback"| Edge
    Edge -->|"HTTPS / TLS (OTP, Reset, Support Alerts)"| Resend["Resend Email API (External Transfer)"]
    Teacher -.->|"Optional OAuth Token"| GoogleAuth["Google Identity Services"]
```

### Sub-Processor & Destination Register
| Sub-Processor | Purpose | Data Transferred | Jurisdiction / Safeguard |
| :--- | :--- | :--- | :--- |
| **Core Hosting (Railway / Pantech)** | Application runtime, PostgreSQL DB, scan storage | Account records, rubrics, scores, uploaded script images | US/EU (Railway SOC 2 Type II + DPA) or Nigeria (Pantech dedicated stack, NDPA 2023) |
| **Google Cloud / Gemini API (Paid Tier)** | Transient OCR and rubric grading inference | Uploaded script image + teacher rubric (no student contact PII) | Global / US (Google Cloud Data Processing Addendum & SCCs, zero public training) |
| **Resend** | Transactional OTP, password reset, support alerts | Educator name and email address only (zero student data) | US (Resend DPA & SOC 2 Type II) |
| **Google Identity Services** | Optional "Continue with Google" login | Educator email and Google profile name (only if selected) | Global / US (Google OAuth / DPA) |

---

## 7. Quick Checklist of What YOU Must Supply Before Submission

1. **RDB Certificate of Incorporation** (PDF) - if ScoreAce is not registered with RDB yet, register first at `org.rdb.rw` (or attach your foreign CAC certificate + a signed Rwanda Local Representative Agreement).
2. **Official Kigali physical address, company phone number, and RDB/TIN number** to fill the `[INSERT ...]` fields above.
3. **Named Data Protection Officer (DPO)** residing in Rwanda (full name, National ID / Passport number, phone, signature).
4. **Download official NCSA forms** from `dpo.gov.rw` (click **Apply as a Data Controller** and **Apply as a Data Processor** from the page in your screenshot).
5. **Download standard vendor DPAs (for Stage 2):** Google Cloud/Gemini DPA, Railway DPA (or Pantech hosting agreement), and Resend DPA.
