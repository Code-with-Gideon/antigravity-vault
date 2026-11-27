# ALU CampusCare — Official Brand Identity, Google Sign-In & Figma UI/UX Design Suite

## 1. Real-Life Analogy (Sayed Protocol)

Think of **ALU CampusCare** like a newly built campus building at African Leadership University:
1. **The Architectural Blueprints (Figma Design Suite)**: Before laying bricks, an architect draws the floor plans (Low-Fidelity Wireframes), selects the exact building paint and signage (ALU Brand Design System `#002E6D` & `#D00D2D`), and renders 3D room walkthroughs (High-Fidelity Mobile Artboards).
2. **The Official University Crest & Paint (ALU Brand Overhaul)**: Instead of generic blue walls, every entrance banner, launcher icon, favicon, and status pill carries the exact pixel-sampled **ALU Navy (`#002E6D`)**, **ALU Red (`#D00D2D`)**, and **ALU Grey (`#77818D`)** from the official university wordmark.
3. **The Smart ID Badge Scanner (Continue with Google)**: Students (`@alustudent.com`) and Staff (`@alueducation.com`) tap once to sign in with their institutional Google account, while non-ALU accounts are automatically turned away at the gate.

---

## 2. Pre-Implementation Figma UI/UX Design Suite (`docs/figma/`)

All Figma vector artboards (`393 × 852 px`) and the all-in-one master canvas (`3160 × 2120 px`) have been generated in [`docs/figma/`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/README.md) with named `<g id="...">` layers so they unpack into editable **Frames, Component Groups, Vector Logos, and Text Layers** when dragged onto any Figma canvas.

````carousel
![Master Figma Board — All Screens, Wireframes & Design System](/C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/ALU_CampusCare_Master_Figma_Board.svg)
<!-- slide -->
![00. Official ALU Brand & Design System Tokens](/C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/00_Design_System_and_Tokens.svg)
<!-- slide -->
![01. Low-Fidelity Structural Wireframes](/C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/01_Low_Fidelity_Wireframes.svg)
<!-- slide -->
![02. Login Screen with Institutional Google Sign-In](/C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/02_Login_Screen.svg)
<!-- slide -->
![03. Institutional Registration Screen with Role Detection](/C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/03_Register_Screen.svg)
<!-- slide -->
![04. Student Home Screen — Light Mode (#F4F6FA) & Dark Mode (#00132F)](/C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/04_Student_Home_Light_and_Dark.svg)
<!-- slide -->
![05. Report an Incident Form](/C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/05_Create_Incident_Screen.svg)
<!-- slide -->
![06. Incident Details & 3-Stage Status Timeline Stepper](/C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/06_Incident_Details_and_Timeline.svg)
<!-- slide -->
![07. Staff Triage Dashboard & Status Update Modal](/C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/07_Staff_Triage_and_Modal.svg)
````

### How to Open in Figma or Browser
- **Import into Figma**: Open [figma.com](https://www.figma.com), create a new Design File, and drag [`ALU_CampusCare_Master_Figma_Board.svg`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/ALU_CampusCare_Master_Figma_Board.svg) (or any individual screen from [`docs/figma/screens/`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/screens/)) directly onto the canvas.
- **Interactive Browser Workspace**: Open [`Figma_Canvas_Preview.html`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/docs/figma/Figma_Canvas_Preview.html) in Chrome to pan, zoom, switch artboards, and inspect the 1:1 Flutter token mappings.

---

## 3. Official ALU Brand & Launcher Icon Overhaul

| Brand Token | Sampled Hex | RGB | Application Usage |
| :--- | :--- | :--- | :--- |
| **ALU Primary Navy** | `#002E6D` | `RGB(0, 46, 109)` | Primary buttons, AppBars, Auth headers, Student Hero banner, Launcher icon background |
| **ALU Crimson Red** | `#D00D2D` | `RGB(208, 13, 45)` | Top 5px signature accent stripe, LIVE badge, urgent categories, active badges |
| **ALU Slate Grey** | `#77818D` | `RGB(119, 129, 141)` | Secondary metadata, light-mode subtle text, official light-surface ALU wordmark |
| **ALU Deep Navy (Dark)** | `#00132F` | `RGB(0, 19, 47)` | Dark-mode scaffold background paired with `#051F48` elevated cards |

- **25 Platform Icons & Favicons**: Generated from the lossless ALU crest across `android/app/src/main/res/mipmap-*/ic_launcher.png`, `ios/Runner/Assets.xcassets/AppIcon.appiconset/`, and `web/favicon.png`.
- **In-App Brand Widgets**: Created [`AluBrandHeader`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/lib/widgets/alu_brand.dart#L8-L90) and [`AluMark`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/lib/widgets/alu_brand.dart#L95-L128) in [`lib/widgets/alu_brand.dart`](file:///C:/Users/HP/Flutter%20Projects/Formative_assignment2/lib/widgets/alu_brand.dart).

---

## 4. Updated Technical Report Deliverable

- **Word Document (`.docx`)**: [`GideonOlowoyo_Assignment2_Latest.docx`](file:///C:/Users/HP/Downloads/GideonOlowoyo_Assignment2_Latest.docx) (and [`CampusCare_Technical_Report.docx`](file:///C:/Users/HP/.gemini/antigravity-cli/brain/8c70f8df-6e06-4232-b4e6-eb89c1652d23/CampusCare_Technical_Report.docx)) updated with Section 5.1 (Google Sign-In & SHA-1 OAuth verification) and Section 6 (3-Stage Figma UI/UX Design Workflow & ALU Brand Token System).
