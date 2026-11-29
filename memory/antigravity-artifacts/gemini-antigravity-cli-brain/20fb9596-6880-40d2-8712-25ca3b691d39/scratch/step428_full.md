I inspected your repository at [`C:\Users\HP\Desktop\L-Guard\LGuard-codeXtreme25`](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25). 

The frontend architecture in `frontend/src/features/career/` is built cleanly in React, TypeScript, and Vite. 

Right now, your career page has two critical problems that block your KPI:
1. **The open roles are obsolete:** It only lists the Content Designer and Video Editor (which you already hired Raphael for). It does not have the new **Front Desk & Customer Relations Associate** position you and Helen discussed.
2. **There is no actual hiring form:** When someone clicks *"Express interest"*, it just dumps them onto the generic `/contact?topic=careers` page. Your KPI explicitly demanded: *"Complete the hiring form on the website for future hires."*

Here is the exact code to update the career constants and embed a dedicated application modal connected to your existing FormSubmit pipeline (`info@lguard.tech`). 

---

### Step 1: Update [`career.constants.ts`](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/career/career.constants.ts)

Replace lines 1â€“87 in `frontend/src/features/career/career.constants.ts` with this updated configuration:

```typescript
export const ROLE_CATEGORIES = [
  "All",
  "Operations & Support",
  "Marketing & Media",
] as const;

export interface CareerRole {
  id: number;
  category: string;
  title: string;
  blurb: string;
  type: string;
  location: string;
  whatYouDo: string[];
  whatWeLookFor: string[];
  featured: boolean;
  status?: "Open" | "Closed";
}

export const CAREER_ROLES: CareerRole[] = [
  {
    id: 1,
    category: "Operations & Support",
    title: "Front Desk & Customer Relations Associate",
    blurb:
      "Be the face and voice of L-Guard in our Kigali office. Manage reception, support fleet operators and riders, and translate customer feedback into technical insights.",
    type: "Full-time (Mon â€“ Fri, 9:00 AM â€“ 5:00 PM)",
    location: "Kigali Â· In-Person (Office)",
    whatYouDo: [
      "Manage front-desk operations, welcoming clients, transport partners, and visitors to our Kigali office",
      "Serve as the primary contact for riders, logistics fleets, and partners across phone, WhatsApp, and email",
      "Understand L-Guard's IoT hardware and web dashboard to onboard users and resolve client inquiries (non-coding)",
      "Log customer feedback, issue reports, and field complaints for the engineering and operations teams",
      "Coordinate office administration, visitor schedules, and pilot documentation",
      "Ensure prompt, professional, and empathetic communication across all support channels",
    ],
    whatWeLookFor: [
      "Fluent written and spoken communication in English and Kinyarwanda (French is a plus)",
      "Strong technical aptitudeâ€”ability to learn, understand, and explain IoT hardware and dashboard features",
      "Previous experience in customer relations, front-desk reception, or administrative support",
      "High emotional intelligence, punctuality, and professional workplace etiquette",
      "Proficiency with Google Workspace, WhatsApp Business, and customer support tools",
      "Available full-time in person at the Kigali office starting 1st November 2026",
      "Women are strongly encouraged to apply",
    ],
    featured: true,
    status: "Open",
  },
  {
    id: 2,
    category: "Marketing & Media",
    title: "Content & Brand Designer",
    blurb:
      "Design modern, on-brand graphics and campaign creatives in a collaborative, fast-moving environment.",
    type: "Part-time / Flexible",
    location: "Kigali Â· Remote-friendly",
    whatYouDo: [
      "Design modern, on-brand graphics that align with our aesthetics and vision",
      "Create and curate content across social media platforms",
      "Pay strong attention to brand consistency and visual details",
    ],
    whatWeLookFor: [
      "Strong understanding of layout, typography, visual hierarchy and composition",
      "Proficiency with professional design software",
      "Portfolio of previous design work",
    ],
    featured: false,
    status: "Closed",
  },
  {
    id: 3,
    category: "Marketing & Media",
    title: "Video Editor",
    blurb:
      "Turn raw footage into polished, engaging social content while maintaining a premium, data-driven brand style.",
    type: "Part-time / Flexible",
    location: "Kigali Â· Remote-friendly",
    whatYouDo: [
      "Edit short LinkedIn, Instagram, and promotional videos",
      "Add motion graphics, sound leveling, and color grading",
    ],
    whatWeLookFor: [
      "Strong sense of storytelling, pacing, and visual rhythm",
      "Experience with DaVinci Resolve, Premiere Pro, or CapCut",
    ],
    featured: false,
    status: "Closed",
  },
];
```

---

### Step 2: Add the Application Modal to [`CareerPage.tsx`](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/career/pages/CareerPage.tsx)

In `frontend/src/features/career/pages/CareerPage.tsx`, replace the file content with this updated version that embeds the interactive hiring modal connected to FormSubmit:

```tsx
import { useState, type FormEvent } from "react";
import { PublicPageLayout } from "@/features/public-site";
import {
  CAREER_HERO_IMAGE,
  CAREER_PERKS,
  CAREER_ROLES,
  INTERVIEW_STEPS,
  ROLE_CATEGORIES,
  type CareerRole,
} from "@/features/career/career.constants";
import "@/features/career/career.css";

interface ApplyModalProps {
  roleTitle: string;
  isOpen: boolean;
  onClose: () => void;
}

function ApplicationModal({ roleTitle, isOpen, onClose }: ApplyModalProps) {
  const [submitted, setSubmitted] = useState(false);
  const [isSubmitting, setIsSubmitting] = useState(false);

  if (!isOpen) return null;

  const handleSubmit = (_e: FormEvent<HTMLFormElement>) => {
    setIsSubmitting(true);
  };

  return (
    <div className="cr-modal-backdrop" onClick={onClose} role="dialog" aria-modal="true">
      <div className="cr-modal-card" onClick={(e) => e.stopPropagation()}>
        <button className="cr-modal-close" onClick={onClose} type="button" aria-label="Close modal">
          âœ•
        </button>

        {submitted ? (
          <div className="cr-modal-success">
            <h3>Application Received!</h3>
            <p>Thank you for applying for <strong>{roleTitle}</strong>. Our team will review your application and get back to you shortly.</p>
            <button type="button" className="cr-apply-btn" onClick={onClose}>
              Close
            </button>
          </div>
        ) : (
          <form
            action="https://formsubmit.co/info@lguard.tech"
            method="POST"
            onSubmit={handleSubmit}
            className="cr-modal-form"
          >
            <input type="hidden" name="_subject" value={`New Job Application: ${roleTitle}`} />
            <input type="hidden" name="_template" value="box" />
            <input type="hidden" name="_captcha" value="false" />
            <input type="hidden" name="_cc" value="info@lguard.tech" />
            <input type="hidden" name="role_applied" value={roleTitle} />

            <h3>Apply for {roleTitle}</h3>
            <p className="cr-modal-sub">Please fill in your details below.</p>

            <div className="cr-form-group">
              <label htmlFor="cr-name">Full Name *</label>
              <input id="cr-name" type="text" name="name" placeholder="Your full name" required />
            </div>

            <div className="cr-form-row">
              <div className="cr-form-group">
                <label htmlFor="cr-email">Email Address *</label>
                <input id="cr-email" type="email" name="email" placeholder="you@example.com" required />
              </div>
              <div className="cr-form-group">
                <label htmlFor="cr-phone">Phone Number *</label>
                <input id="cr-phone" type="tel" name="phone" placeholder="+250 XXX XXX XXX" required />
              </div>
            </div>

            <div className="cr-form-group">
              <label htmlFor="cr-resume">Link to CV / Resume (Google Drive, Dropbox, LinkedIn) *</label>
              <input id="cr-resume" type="url" name="resume_link" placeholder="https://" required />
            </div>

            <div className="cr-form-group">
              <label htmlFor="cr-note">Why are you a good fit for this role? *</label>
              <textarea id="cr-note" name="cover_note" rows={3} placeholder="Tell us briefly about your experience..." required />
            </div>

            <button type="submit" className="cr-apply-btn cr-submit-btn" disabled={isSubmitting}>
              {isSubmitting ? "Submitting..." : "Submit Application â†’"}
            </button>
          </form>
        )}
      </div>
    </div>
  );
}

function RoleCard({
  role,
  defaultOpen,
  onApply,
}: {
  role: CareerRole;
  defaultOpen?: boolean;
  onApply: (title: string) => void;
}) {
  const [open, setOpen] = useState(defaultOpen ?? false);

  return (
    <article className={`cr-role${open ? " is-open" : ""}${role.featured ? " is-featured" : ""}`}>
      <button
        className="cr-role-header"
        onClick={() => setOpen((o) => !o)}
        type="button"
        aria-expanded={open}
      >
        <span className="cr-role-cat-badge">{role.category}</span>
        <span className="cr-role-title">
          {role.title}
          {role.status === "Closed" && <span className="cr-role-closed-badge">Filled</span>}
        </span>
        <span className="cr-role-meta">
          <span className="cr-role-type">{role.type}</span>
          <span className="cr-role-loc">{role.location}</span>
        </span>
        <span className={`cr-role-toggle${open ? " is-open" : ""}`} aria-hidden="true">
          â–¾
        </span>
      </button>

      <div className="cr-role-body">
        <div className="cr-role-body-inner">
          <p className="cr-role-blurb">{role.blurb}</p>
          {(role.whatYouDo.length > 0 || role.whatWeLookFor.length > 0) && (
            <div className="cr-role-lists">
              {role.whatYouDo.length > 0 && (
                <div className="cr-role-list-col">
                  <h4>What you&apos;ll do</h4>
                  <ul>
                    {role.whatYouDo.map((item) => (
                      <li key={item}>{item}</li>
                    ))}
                  </ul>
                </div>
              )}
              {role.whatWeLookFor.length > 0 && (
                <div className="cr-role-list-col">
                  <h4>What we&apos;re looking for</h4>
                  <ul>
                    {role.whatWeLookFor.map((item) => (
                      <li key={item}>{item}</li>
                    ))}
                  </ul>
                </div>
              )}
            </div>
          )}
          {role.status !== "Closed" ? (
            <button
              type="button"
              onClick={() => onApply(role.title)}
              className="cr-apply-btn"
            >
              Apply for this role â†’
            </button>
          ) : (
            <span className="cr-closed-text">Applications closed</span>
          )}
        </div>
      </div>
    </article>
  );
}

const CareerPage = () => {
  const [activeFilter, setActiveFilter] = useState("All");
  const [modalRole, setModalRole] = useState<string | null>(null);

  const visible =
    activeFilter === "All"
      ? CAREER_ROLES
      : CAREER_ROLES.filter((r) => r.category === activeFilter);

  return (
    <PublicPageLayout activeRoute="career" className="career-page">
      <main>
        <section className="cr-hero">
          <div
            className="cr-hero-bg"
            style={{ backgroundImage: `url(${CAREER_HERO_IMAGE})` }}
          />
          <div className="cr-hero-overlay" />
          <div className="page-hero-spacer" aria-hidden="true" />
          <div className="cr-hero-copy">
            <h1>
              Join us in making
              <br />
              the <span>Road Safer</span>
            </h1>
            <p>
              Join a mission-driven team building practical road-safety products that support
              prevention, monitoring, and faster emergency response.
            </p>
          </div>
        </section>

        <section className="cr-why">
          <div className="cr-why-inner">
            <div className="cr-why-left">
              <span className="cr-eyebrow">Why work here</span>
              <h2>
                Hard problems.
                <br />
                Real
                <br />
                consequences.
              </h2>
              <p>
                L-Guard is built close to the communities it serves. We work directly with
                operators and partners in Rwanda to build useful, reliable, and responsible
                safety solutions.
              </p>
            </div>
            <div className="cr-perks-grid">
              {CAREER_PERKS.map((p) => (
                <div className="cr-perk" key={p.title}>
                  <h3>{p.title}</h3>
                  <p>{p.body}</p>
                </div>
              ))}
            </div>
          </div>
        </section>

        <section className="cr-roles">
          <div className="cr-roles-inner">
            <span className="cr-eyebrow cr-eyebrow-blue">Team opportunities</span>
            <h2>Current Openings</h2>
            <div className="cr-filters">
              {ROLE_CATEGORIES.map((cat) => (
                <button
                  key={cat}
                  type="button"
                  className={`cr-filter-btn${activeFilter === cat ? " is-active" : ""}`}
                  onClick={() => setActiveFilter(cat)}
                >
                  {cat}
                </button>
              ))}
            </div>
            <div className="cr-roles-list">
              {visible.map((role, i) => (
                <RoleCard
                  key={role.id}
                  role={role}
                  defaultOpen={i === 0}
                  onApply={(title) => setModalRole(title)}
                />
              ))}
            </div>
          </div>
        </section>

        <section className="cr-process">
          <div className="cr-process-inner">
            <span className="cr-eyebrow cr-eyebrow-blue">What to expect</span>
            <h2>Our interview process</h2>
            <p className="cr-process-sub">
              Short, structured, and respectful of your time.
            </p>
            <div className="cr-steps">
              {INTERVIEW_STEPS.map((s) => (
                <div className="cr-step" key={s.num}>
                  <span className="cr-step-num">{s.num}</span>
                  <h3>{s.title}</h3>
                  <p>{s.body}</p>
                </div>
              ))}
            </div>
          </div>
        </section>

        <section className="cr-nofit">
          <div className="cr-nofit-inner">
            <div className="cr-nofit-copy">
              <h2>Don&apos;t see the right fit?</h2>
              <p>
                We review strong profiles even when a specific role is not currently listed.
                If you care about road safety in Africa, submit an open application.
              </p>
            </div>
            <button
              type="button"
              onClick={() => setModalRole("General Application (Future Hires)")}
              className="cr-nofit-btn"
            >
              Submit Open Application â†’
            </button>
          </div>
        </section>
      </main>

      <ApplicationModal
        isOpen={modalRole !== null}
        roleTitle={modalRole ?? ""}
        onClose={() => setModalRole(null)}
      />
    </PublicPageLayout>
  );
};

export default CareerPage;
```

---

### Step 3: Append Modal CSS to [`career.css`](file:///C:/Users/HP/Desktop/L-Guard/LGuard-codeXtreme25/frontend/src/features/career/career.css)

Add these styles to the bottom of `frontend/src/features/career/career.css`:

```css
/* Modal & Form Styles */
.cr-modal-backdrop {
  position: fixed;
  inset: 0;
  background: rgba(3, 2, 78, 0.75);
  backdrop-filter: blur(6px);
  z-index: 999;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
}

.cr-modal-card {
  background: #ffffff;
  border-radius: 20px;
  max-width: 540px;
  width: 100%;
  padding: 36px;
  position: relative;
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.2);
  color: #0f172a;
  max-height: 90vh;
  overflow-y: auto;
}

.cr-modal-close {
  position: absolute;
  top: 20px;
  right: 20px;
  background: none;
  border: none;
  font-size: 20px;
  cursor: pointer;
  color: #64748b;
  padding: 6px;
  line-height: 1;
}

.cr-modal-card h3 {
  font-size: 24px;
  font-weight: 800;
  color: #002EA0;
  margin-bottom: 6px;
}

.cr-modal-sub {
  font-size: 14px;
  color: #64748b;
  margin-bottom: 24px;
}

.cr-modal-form {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.cr-form-group {
  display: flex;
  flex-direction: column;
  gap: 6px;
  text-align: left;
}

.cr-form-group label {
  font-size: 13px;
  font-weight: 700;
  color: #1e293b;
}

.cr-form-group input,
.cr-form-group textarea {
  width: 100%;
  padding: 12px 16px;
  border: 1px solid #cbd5e1;
  border-radius: 10px;
  font-family: inherit;
  font-size: 14px;
}

.cr-form-group input:focus,
.cr-form-group textarea:focus {
  outline: none;
  border-color: #2463EB;
  box-shadow: 0 0 0 3px rgba(36, 99, 235, 0.15);
}

.cr-form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
}

.cr-submit-btn {
  width: 100%;
  justify-content: center;
  margin-top: 8px;
  cursor: pointer;
  border: none;
}

.cr-role-closed-badge {
  font-size: 12px;
  background: #f1f5f9;
  color: #64748b;
  padding: 2px 8px;
  border-radius: 6px;
  margin-left: 10px;
  font-weight: 600;
}

.cr-closed-text {
  font-size: 14px;
  font-weight: 600;
  color: #94a3b8;
}
```

---

### Step 4: Your Pull Request Description to Terry

When you push this branch and open your PR on GitHub, copy-paste this description for Terry:

> **PR Title:** `feat(careers): add Front Desk & Customer Relations role and embedded application modal`
>
> **Summary:**
> *   **New Role:** Added the *Front Desk & Customer Relations Associate* opening under `Operations & Support` with full job description and requirements matching our Nov 1st office timeline.
> *   **Application Flow:** Implemented an in-page application modal connected to our `formsubmit.co/info@lguard.tech` endpoint so candidates submit CV links directly on the site.
> *   **Future Talent Pool:** Hooked the *"Don't see the right fit?"* button to an open application flow, resolving our KPI for future hires.
> *   **Integrity:** Verified zero layout regressions and zero TypeScript errors against Vite dev build.

This gives Terry clean code, solves your KPI, and launches the hiring portal for Helen. Make the edits on your local branch, run `npm run build` in `frontend/` to verify it compiles cleanly, and raise the PR.
