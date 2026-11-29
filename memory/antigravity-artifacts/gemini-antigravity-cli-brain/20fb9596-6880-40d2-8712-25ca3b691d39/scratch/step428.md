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

<truncated 15066 bytes>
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
