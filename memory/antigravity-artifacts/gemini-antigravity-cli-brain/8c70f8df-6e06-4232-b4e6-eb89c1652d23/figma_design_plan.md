# Implementation Plan: Pre-Implementation Figma UI/UX Design Suite (`ALU CampusCare`)

## Goal Description
To demonstrate a rigorous **design-first engineering workflow** (Wireframes $\rightarrow$ Design System Tokens $\rightarrow$ High-Fidelity Mockups $\rightarrow$ Flutter Implementation) for the **UI/UX Design & User Experience (6 pts)** and **Report Quality (5 pts)** rubric criteria, we will build a complete Figma design package for **ALU CampusCare**.

Because Figma natively converts structured `.svg` files into editable **Figma Frames, Auto-Aligned Groups, Vector Shapes, and Text Layers** on drag-and-drop, we will generate:
1. **Editable Vector Figma Files (`docs/figma/*.svg`)**: Individual mobile screen frames (`393 × 852` iPhone 15 Pro viewport) plus a master multi-screen canvas (`ALU_CampusCare_Master_Figma_Board.svg`) that you can drag straight into Figma (`figma.com`) to get a complete, layered Figma project in seconds.
2. **Low-Fidelity Wireframes + High-Fidelity Mockups**: Shows the progression from early structural wireframes to the final pixel-sampled ALU Navy (`#002E6D`) and ALU Red (`#D00D2D`) interface.
3. **Interactive Figma Prototype Canvas (`docs/figma/Figma_Canvas_Preview.html`)**: A self-contained, pan-and-zoom canvas with prototype flow noodles, layer tree, and token inspector for instant screenshots in your PDF report and demo video.
4. **Technical Report Update**: Embeds the UI/UX wireframing and Figma design rationale into `CampusCare_Technical_Report.md` and regenerates the Word/PDF deliverables.

---

## User Review Required

> [!IMPORTANT]
> **How You Will Import into Figma (`figma.com`)**
> 1. Open [figma.com](https://www.figma.com), create a **New Design File**, and name it **`ALU CampusCare — UI/UX Design System & Screens`**.
> 2. Drag and drop `docs/figma/ALU_CampusCare_Master_Figma_Board.svg` (or the individual screen SVGs) directly onto the canvas.
> 3. Figma will automatically unpack every screen into an editable Frame with named layers, text nodes, status badges, and the official ALU wordmark.

---

## Proposed Changes

### 1. Figma Vector Generator & Design System Board

#### [NEW] [generate_figma_suite.js](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/generate_figma_suite.js)
A deterministic Node.js script that outputs crisp, layered SVG frames with proper Figma layer naming (`id` attributes map to Figma layer names) and embeds the official ALU brand palette (`#002E6D`, `#D00D2D`, `#77818D`).

---

### 2. Editable Figma SVG Screens & Wireframes (`docs/figma/`)

```mermaid
flowchart LR
    W["00. Low-Fi Wireframes\n(Greyscale Layout Exploration)"] --> DS["01. ALU Design System\n(Tokens, Typography, Components)"]
    DS --> S1["02. Auth Flow\n(Login & Auto-Role Register)"]
    S1 --> S2["03. Student Flow\n(Home, Create Report, My Reports)"]
    S2 --> S3["04. Resolution Flow\n(Incident Details & Staff Triage)"]
```

#### [NEW] [00_Design_System_and_Tokens.svg](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/screens/00_Design_System_and_Tokens.svg)
- **Color Swatches**: ALU Navy `#002E6D`, ALU Red `#D00D2D`, ALU Grey `#77818D`, Dark Navy `#00132F`, Status Amber `#D97706`, Status Blue `#2563EB`, Status Emerald `#059669`.
- **Typography Scale**: Display `30px w800`, Heading `22px w800`, Section Title `18px w700`, Body `14px w500`, Caption `11px w600`.
- **Reusable Component Sheet**: `AluHorizontalLogo`, `AluMark`, `AluSplitBar`, `CategoryChip` (all 6 categories), `StatusBadge` (all 4 states), `IncidentCard`, and `GoogleSignInButton`.

#### [NEW] [01_Low_Fidelity_Wireframes.svg](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/screens/01_Low_Fidelity_Wireframes.svg)
- 4 structural greyscale wireframes (Login, Student Home, Report Form, Incident Timeline) with layout annotations (thumb-zone FAB placement, 3-step status visibility, category grid).

#### [NEW] [02_Login_Screen.svg](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/screens/02_Login_Screen.svg)
- `393 × 852` frame matching [`login_screen.dart`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/lib/screens/auth/login_screen.dart): `#002E6D` ALU Navy hero, official horizontal ALU logo, red/white split bar, email/password fields, `OR` divider, and `Continue with Google` button.

#### [NEW] [03_Register_Screen.svg](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/screens/03_Register_Screen.svg)
- `393 × 852` frame matching [`register_screen.dart`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/lib/screens/auth/register_screen.dart): `AluMark` header, full name, institutional email input, live `@alustudent.com` auto-detected role banner, and Google sign-up option.

#### [NEW] [04_Student_Home_Light_and_Dark.svg](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/screens/04_Student_Home_Light_and_Dark.svg)
- Side-by-side Light Mode (`#F4F6FA`) and Dark Mode (`#00132F`) frames of [`student_home_screen.dart`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/lib/screens/student/student_home_screen.dart): `AluMark` greeting bar, `#002E6D` hero card with 5px `#D00D2D` top stripe and `LIVE` pill, 4 `StatsSummaryCards`, `Recent Reports` cards, and notched bottom bar with `#D00D2D` `+` FAB.

#### [NEW] [05_Create_Incident_Screen.svg](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/screens/05_Create_Incident_Screen.svg)
- `393 × 852` frame matching [`create_incident_screen.dart`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/lib/screens/student/create_incident_screen.dart): 6-category selector grid, title & description fields, location dropdown (`Block B - Classrooms`), photo attachment preview box, and `Submit Report` button.

#### [NEW] [06_Incident_Details_and_Timeline.svg](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/screens/06_Incident_Details_and_Timeline.svg)
- `393 × 852` frame matching [`incident_details_screen.dart`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/lib/screens/student/incident_details_screen.dart): category & status pills, reporter metadata card, 3-node `StatusTimeline` stepper (`Submitted` $\rightarrow$ `In Progress` $\rightarrow$ `Resolved`), audit log entries, description, and attached photo card.

#### [NEW] [07_Staff_Triage_and_Modal.svg](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/screens/07_Staff_Triage_and_Modal.svg)
- `393 × 852` frame matching [`staff_dashboard_screen.dart`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/lib/screens/staff/staff_dashboard_screen.dart): `ALU Staff Triage` header, campus-wide summary metrics, status filter bar, and an overlay frame showing the `Update Incident Status` staff resolution modal.

#### [NEW] [ALU_CampusCare_Master_Figma_Board.svg](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/ALU_CampusCare_Master_Figma_Board.svg)
- A single `3800 × 2400` master artboard combining the Design System, Low-Fidelity Wireframes, and all 8 High-Fidelity screens with prototype connector arrows so a single drag-and-drop into Figma populates your entire project canvas.

---

### 3. Interactive Figma Workspace Viewer & Report Documentation

#### [NEW] [Figma_Canvas_Preview.html](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/Figma_Canvas_Preview.html)
- Interactive browser view styled as a Figma workspace (left layer hierarchy, infinite zoomable canvas with prototype flow lines, right design token inspector) for quick viewing and high-resolution report screenshots.

#### [MODIFY] [CampusCare_Technical_Report.md](file:///C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/CampusCare_Technical_Report.md)
- Expand **Section 6 (UI/UX Design Decisions)** with a subsection on **Pre-Development Wireframing, Figma Design System, and ALU Brand Token Calibration**, and rebuild `GideonOlowoyo_Assignment2_Latest.docx`.

---

## Verification Plan

### Automated Verification
1. Run `node docs/figma/generate_figma_suite.js` and verify all SVG files and `Figma_Canvas_Preview.html` are generated cleanly with valid XML/SVG structure.
2. Render a high-resolution PNG preview of the master Figma board to inspect visual alignment, typography, and exact `#002E6D` / `#D00D2D` brand colors.
3. Run `dart analyze` to ensure the Flutter project remains at 0 warnings and 0 errors.

### Manual Verification
- Drag `docs/figma/ALU_CampusCare_Master_Figma_Board.svg` into a blank Figma file at [figma.com](https://www.figma.com) to confirm all frames and text layers are editable.
