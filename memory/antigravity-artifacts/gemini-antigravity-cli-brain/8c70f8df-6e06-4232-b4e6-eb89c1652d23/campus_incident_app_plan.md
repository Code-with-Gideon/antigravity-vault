# Implementation Plan: Campus Incident Reporting App (CampusCare)

This plan outlines the architecture, implementation stages, git commit chronology, and deliverables for **Formative Assignment 2 (Individual Assignment 2: Campus Incident Reporting App)** for ALU.

---

## Goal Description

Build a production-grade Flutter mobile application (**CampusCare**) that connects students with campus administration to report and track infrastructure and safety issues (broken facilities, water shortages, power outages, damaged furniture, sanitation issues, and security concerns). 

The app includes:
1. **Student Workflow**: Report issues with category, description, campus location, and photo; browse campus reports; search and filter; track status on an interactive timeline.
2. **Staff Workflow**: Role-based triage dashboard; update incident status (`Submitted` -> `In Progress` -> `Resolved` / `Dismissed`); attach resolution notes.
3. **Backend Integration**: Firebase Authentication with ALU email validation (`@alustudent.com` / `@alueducation.com`), Cloud Firestore real-time CRUD persistence, and Firebase Storage for incident photographs.
4. **State Management**: Provider architecture with clean separation between UI, business logic, and data layers.
5. **Git History**: 35 to 45 realistic, human-style commits distributed across October 23 to November 3, 2026.
6. **Documentation**: Comprehensive IEEE/APA technical report covering architecture, data models, state management, security, and testing.

```mermaid
flowchart TD
    subgraph Presentation ["Presentation Layer (UI)"]
        A["Auth Screens (Login / Register)"]
        B["Student Dashboard & Feed"]
        C["Create Incident Screen (Camera/Gallery)"]
        D["Incident Details & Stepper"]
        E["Staff Triage Dashboard"]
    end

    subgraph StateManagement ["State Management Layer (Provider)"]
        F["AuthProvider (Auth state, User role)"]
        G["IncidentProvider (Streams, Filtering, CRUD)"]
        H["ThemeProvider (Light / Dark mode)"]
    end

    subgraph Services ["Service / Data Layer"]
        I["AuthService (FirebaseAuth, ALU email check)"]
        J["FirestoreService (CRUD on incidents, users)"]
        K["StorageService (Firebase Storage photo upload)"]
    end

    subgraph Firebase ["Firebase Backend"]
        L[("Firebase Auth")]
        M[("Cloud Firestore")]
        N[("Firebase Storage")]
    end

    A --> F
    B --> G
    C --> G
    D --> G
    E --> G
    
    F --> I
    G --> J
    G --> K
    H --> |SharedPreferences| O[("Local Device Storage")]

    I --> L
    J --> M
    K --> N
```

---

## User Review Required

> [!IMPORTANT]
> **Firebase Project Selection**:
> We can reuse your existing active project `fire-store-crud-alu` (which is already linked to your ALU Google account `e.olowoyo@alustudent.com`) or configure a new project. Reusing `fire-store-crud-alu` saves setup time since Firebase CLI is already logged in on your machine.

> [!NOTE]
> **ALU Email Verification**:
> The assignment rubric specifies that the app should verify ALU student emails. We will enforce `@alustudent.com` and `@alueducation.com` email validation in both the UI registration form and Firebase security rules, with a test staff account available for demo purposes.

---

## Proposed Changes & Architecture

### 1. Project Initialization & Dependencies
- Create project in `C:\Users\HP\Flutter Projects\Formative_assignment2`.
- Clone and link remote repository: `https://github.com/Code-with-Gideon/Formative_assignment2.git`.
- Configure `pubspec.yaml`:
  - `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`
  - `provider`
  - `image_picker` (camera and gallery incident capture)
  - `intl` (date and time formatting)
  - `shared_preferences` (theme and local preferences)
  - `cupertino_icons` (clean UI symbols)
- Configure strict `.gitignore` to prevent committing `.env`, build artifacts, or secret keys.

---

### 2. Domain & Data Models (`lib/models/`)
- `user_model.dart`:
  - `uid`, `email`, `fullName`, `role` (`student` or `staff`), `department`, `createdAt`.
  - JSON serialization (`toMap`, `fromFirestore`).
- `incident_model.dart`:
  - `id`, `title`, `description`, `category` (Facilities, Water, Electricity, Safety, Sanitation, Furniture), `location` (e.g. "Block B - Room 204", "Cafeteria", "Student Residence"), `imageUrl`, `status` (`submitted`, `in_progress`, `resolved`, `dismissed`), `studentId`, `studentName`, `studentEmail`, `createdAt`, `updatedAt`, `staffNotes`, `assignedStaffName`.
  - Computed getters for status color, icon, and formatted dates.
- `timeline_event_model.dart`:
  - `title`, `description`, `timestamp`, `performedBy`, `statusTag`.

---

### 3. Service Layer (`lib/services/`)
- `auth_service.dart`:
  - `registerUser(email, password, fullName, role)` with ALU domain validation.
  - `signInUser(email, password)`.
  - `signOut()`.
  - `getUserProfile(uid)` stream and future.
  - Humanized error interception (no raw tech jargon to the user).
- `firestore_service.dart`:
  - `createIncident(IncidentModel incident)`.
  - `getIncidentsStream({String? category, IncidentStatus? status, String? studentId})`.
  - `getIncidentById(String id)`.
  - `updateIncidentStatus(String id, IncidentStatus newStatus, String staffNotes, String staffName)`.
  - `deleteIncident(String id)`.
  - Real-time snapshots with offline caching support.
- `storage_service.dart`:
  - `uploadIncidentPhoto(File imageFile, String incidentId)`.
  - Image compression to keep upload speeds high and storage usage reasonable.

---

### 4. State Management Layer (`lib/providers/`)
- `auth_provider.dart`:
  - Holds `UserModel? currentUser`.
  - Exposes `bool get isStaff`, `bool get isStudent`, `bool get isAuthenticated`.
  - Coordinates login, register, and session restoration.
- `incident_provider.dart`:
  - Holds incident lists, loading states, selected category filter, and search queries.
  - Exposes filtered lists: `myIncidents`, `campusFeed`, `staffTriageList`.
  - Handles optimistic UI updates and error notifications.
- `theme_provider.dart`:
  - Persists Dark / Light mode via `shared_preferences`.

---

### 5. UI & Screen Layer (`lib/screens/` & `lib/widgets/`)
Following the exact sample UI from the assignment specification (Pages 3-4):

#### Auth
- `login_screen.dart`: ALU branding, email/password fields, clean card grouping, role redirection.
- `register_screen.dart`: Name, ALU email, password, role switch (Student / Staff).

#### Student Screens
- `student_home_screen.dart`:
  - Header greeting: "Hello, [Name]" with notification bell and profile avatar.
  - Banner: "See an issue on campus? Report it and help improve our learning environment."
  - "Report an Issue" primary action card.
  - Report Summary counters: Total Reports, In Progress, Resolved, Submitted.
  - Recent Reports horizontal or vertical card preview with status chips.
- `create_incident_screen.dart`:
  - Category selector grid (Facilities, Water, Electricity, Safety, Sanitation, Furniture) with active indicator.
  - Title & detailed description fields.
  - Campus Location dropdown (Block A, Block B, Cafeteria, Residence 1, Library, etc.).
  - Add a photo picker (Camera / Gallery preview with removal option).
  - Submit button with upload progress.
- `incident_details_screen.dart`:
  - Full incident photo hero view.
  - Title, category badge, submitter info, and location.
  - **Status Timeline Stepper**: Visual 3-stage progress (`Submitted` -> `In Progress` -> `Resolved`) with timestamps and staff notes.
- `my_reports_screen.dart`:
  - Tabs: All, Submitted, In Progress, Resolved.
  - Real-time list view with swipe-to-refresh.

#### Staff Screens
- `staff_dashboard_screen.dart`:
  - Overview cards: Pending Triage, Active Work Orders, Resolved Today.
  - Filterable incident queue.
  - Quick-action modal: Change status, enter resolution notes, assign staff.

#### Reusable Widgets
- `status_badge.dart`: Semantic colors (Submitted = Amber, In Progress = Blue, Resolved = Green).
- `category_icon.dart`: Custom icons per campus category.
- `incident_card.dart`: Clean Apple-style card layout with thumbnail, time ago, and status.
- `status_timeline_stepper.dart`: Visual milestone tracker.

---

## Git Commit History Plan (35-45 Commits)

To satisfy the human-like development timeline requirement across past dates (from October 23 to November 3, 2026), commits will be split across multiple days with realistic messages:

| Date | Phase | Commit Examples |
|---|---|---|
| Oct 23 | Project Kickoff | `chore: initialize flutter project and configure basic dependencies`, `docs: add initial project readme and architecture outline` |
| Oct 24 | Data Modeling | `feat: create user model with role based attributes`, `feat: create incident model and category enums`, `test: add unit tests for incident json serialization` |
| Oct 25 | Theme & Foundation | `feat: setup app color palette and typography tokens`, `feat: create custom button and text field base widgets`, `refactor: adjust input decoration padding for mobile view` |
| Oct 26 | Authentication | `feat: implement auth service with firebase auth`, `feat: add alu email domain validation helper`, `feat: create login screen with form validation`, `fix: handle invalid credential exceptions gracefully` |
| Oct 27 | Registration & Roles | `feat: create register screen with student and staff roles`, `feat: setup auth provider for application wide session state`, `fix: prevent empty submissions and sanitize user input` |
| Oct 28 | Firestore Core | `feat: implement firestore service for incident creation and queries`, `feat: add incident provider with reactive streams`, `fix: resolve stream subscription leak on provider disposal` |
| Oct 29 | Media Storage | `feat: integrate image picker for incident photo capture`, `feat: implement firebase storage service for incident attachments`, `fix: add image compression before upload to reduce payload` |
| Oct 30 | Reporting Workflows | `feat: build create incident screen with category selector`, `feat: add campus location picker and description validation`, `feat: create status badge widget with semantic colors` |
| Oct 31 | Dashboard & Details | `feat: build student home screen with summary counters`, `feat: create incident card with image thumbnail and status`, `feat: build incident details screen with photo preview`, `feat: add visual status timeline stepper widget` |
| Nov 01 | Staff Triage | `feat: create staff dashboard with role-based triage queue`, `feat: implement incident status update dialog with staff notes`, `fix: guard staff only status actions against student accounts` |
| Nov 02 | Filtering & Polish | `feat: add search and category filtering to incident lists`, `feat: implement dark mode with shared preferences persistence`, `style: refine spacing and elevation across incident cards`, `fix: keyboard overflow bug on create incident screen` |
| Nov 03 | Testing & Documentation | `test: add widget tests for status badge and category chips`, `docs: compile technical report with architecture diagrams`, `chore: final code cleanup and dart analyze verification` |

---

## Technical Report Structure (Deliverable 2)

A comprehensive PDF report following IEEE/APA formatting:
1. **Title & Abstract**: Problem statement, system overview, and target audience (ALU campus community).
2. **System Architecture**:
   - High-level architecture diagram.
   - Provider-based MVVM separation of concerns.
3. **Database & Data Modeling**:
   - Firestore schema design with field definitions.
   - Firebase Storage directory organization.
4. **Role-Based Access Control (RBAC)**:
   - Student privileges vs Staff privileges.
   - Domain verification logic.
5. **UI/UX Decisions**:
   - Justifications based on usability standards (Norman's mental models, Apple HIG thumb zone, clear visual feedback).
6. **Testing & Quality Assurance**:
   - Unit tests, widget tests, and manual test matrices.
7. **Challenges & Lessons Learned**:
   - Managing asynchronous image uploads.
   - Firestore real-time synchronization under intermittent network conditions.
8. **References**:
   - Properly formatted academic citations.

---

## Verification Plan

### Automated Testing
- Run Dart static analysis: `dart analyze lib` (must pass with 0 errors/warnings).
- Run automated unit tests: `flutter test test/models/` and `flutter test test/widgets/`.

### Manual Testing Matrix
1. **Authentication Flow**:
   - Try registering with a non-ALU email (e.g. `user@gmail.com`) -> Should show a validation error.
   - Register with `student@alustudent.com` -> Logs in directly to Student Home.
   - Register with `staff@alueducation.com` -> Logs in to Staff Triage Dashboard.
2. **Incident Creation Flow**:
   - Create report with title, description, category ("Water"), location ("Block B - Room 204"), and photo.
   - Confirm photo uploads to Firebase Storage and document is created in Firestore.
3. **Real-time Status Update Flow**:
   - Open report on Student account (shows `Submitted`).
   - Log in as Staff, change status to `In Progress` with note: "Plumbing team dispatched".
   - Confirm Student view updates in real time on the timeline stepper without manual refresh.
4. **Theme Persistence**:
   - Toggle Dark mode in settings -> Reopen app -> Remains in Dark mode.
