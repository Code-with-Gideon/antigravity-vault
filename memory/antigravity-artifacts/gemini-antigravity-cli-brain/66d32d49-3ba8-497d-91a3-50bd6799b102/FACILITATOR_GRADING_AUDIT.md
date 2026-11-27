# Facilitator Evaluation and Codebase Audit: Formative Assignment 2

**Course:** Mobile Application Development (Flutter and Firebase)  
**Student Name:** Erioluwa Gideon Olowoyo (`Code-with-Gideon`)  
**Submitted Document:** `ErioluwaOlowoyo_Assignment2.docx.pdf`  
**GitHub Repository:** [Formative_assignment2](https://github.com/Code-with-Gideon/Formative_assignment2.git)  
**Demonstration Video:** [YouTube Walkthrough (9m 57s)](https://youtu.be/WqbBmW0JinQ)  
**Evaluation Standard:** Strict Academic Facilitator Audit  
**Total Grade Awarded:** **48.5 / 55.0** (88.18% - Grade: A-)

---

## Executive Facilitator Verdict

Make no mistake: this is an impressive project. You built a working Flutter application with a custom design system, clear domain modeling for the ALU Bumbogo campus, clean provider separation, and a detailed 17-page technical report.

However, as your facilitator, I am not here to massage your ego. If this was a production deployment at ALU or a Tier-1 software engineering defense, your app would be ripped apart within five minutes for three major oversights:

1. **You completely dodged Firebase Email Verification.** You wrote regex domain checks on the client, claimed in your report that access is restricted to verified ALU users, and called it a day. That is not email verification. Anyone can register `dean.office@alueducation.com` with password `password123` and immediately seize full staff triage permissions.
2. **Your state management and dependency injection leak in subtle places.** You set up `Provider<StorageService>` in [main.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/main.dart#L36), but inside [create_incident_screen.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/screens/student/create_incident_screen.dart#L40) you bypassed it and instantiated `StorageService()` directly with `new`. You also left an undisposed `TextEditingController` inside your staff status modal, leaking memory on every ticket triage.
3. **Your submission packaging was careless.** You submitted a PDF with a double file extension (`ErioluwaOlowoyo_Assignment2.docx.pdf`), left default boilerplate (`description: "A new Flutter project."`) in your `pubspec.yaml`, pinned a dev-channel Dart SDK, and submitted a video that is 9 minutes 57 seconds long: exactly 3 seconds away from being disqualified for exceeding the 10-minute ceiling.

Below is the complete itemized grading scorecard, followed by an unforgiving technical teardown and concrete code patches.

---

## Official Rubric Scorecard (Total: 48.5 / 55.0)

| Rubric Criteria | Points Available | Score Awarded | Facilitator Rating |
| :--- | :---: | :---: | :--- |
| **1. UI/UX Design & User Experience** | 6.0 | **5.5** | Excellent (Minor UI tab teardown) |
| **2. Firebase Authentication & Session Handling** | 6.0 | **4.5** | Good (Missing genuine email verification) |
| **3. Firebase CRUD Operations & Backend Workflow** | 6.0 | **5.2** | Excellent (Orphaned subcollections on delete) |
| **4. State Management, Architecture & Scalability** | 8.0 | **7.2** | Excellent (DI bypass and zero provider tests) |
| **5. Feature Implementation & Functionality** | 7.0 | **6.5** | Excellent (Missing staff category filter) |
| **6. Technical Explanation & Conceptual Understanding** | 7.0 | **6.5** | Excellent (Video ceiling risk and auth conflation) |
| **7. Code Quality & Maintainability** | 5.0 | **4.2** | Good (Controller leak, dev SDK pin, boilerplate) |
| **8. Report Quality & Technical Reasoning** | 5.0 | **4.3** | Good (Double file extension and test desync) |
| **9. Product Thinking, Originality & Critical Reasoning** | 5.0 | **4.6** | Excellent (Missing ticket upvoting/deduplication) |
| **TOTAL SCORE** | **55.0** | **48.5** | **88.18% (Grade: A-)** |

---

## Detailed Criterion Breakdown and Deductions

### 1. UI/UX Design & User Experience: 5.5 / 6.0 (-0.5 pts)
- **What worked:**
  - Excellent visual alignment with ALU institutional colors (Navy `#002E6D`, Crimson `#D00D2D`, Slate `#77818D`).
  - Pre-implementation Figma artboards (wireframes, design tokens, high-fidelity layouts) documented in `docs/figma/`.
  - Contrast ratios documented against WCAG 2.1 AA/AAA thresholds (15.8:1 Light mode, 14.9:1 Dark mode).
  - 6-tile visual category picker on the submission screen reduces cognitive load.
- **Why points were docked:**
  - **Bottom Navigation State Destruction:** In [student_home_screen.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/screens/student/student_home_screen.dart#L37), you switched tabs using a raw list indexing expression: `pages[_currentIndex == 2 ? 2 : _currentIndex]`. Every time a student taps between Home and Reports, the entire widget subtree is destroyed and rebuilt. All scroll positions, search query state, and loaded card layouts are wiped clean. You should have used an `IndexedStack`.
  - **Dead State Variable:** In [staff_dashboard_screen.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/screens/staff/staff_dashboard_screen.dart#L24), you declared `final String _selectedCategory = 'all';` but never built a category filter widget on the staff screen. It sits there as dead, unwired state.

---

### 2. Firebase Authentication: 4.5 / 6.0 (-1.5 pts)
- **What worked:**
  - Dual sign-in flows: Email/Password and Google OAuth 2.0 with native account selection.
  - Suffix-based automated role detection (`@alueducation.com` mapped to staff, `@alustudent.com` mapped to student).
  - Detailed error mapping in `_parseAuthError()` covering ten distinct `FirebaseAuthException` codes.
- **Why points were docked (CRITICAL FLAW):**
  - **Complete Absence of Email Verification:** The assignment rubric on page 6 states verbatim:
    > *"Email verification is included to ensure the app can only be accessed with ALU email."*
  - You wrote regex domain checking in [validators.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/core/utils/validators.dart#L14-L18) and asserted that this restricts access to verified ALU accounts. **That is factually incorrect.**
  - Checking `email.endsWith('@alueducation.com')` only validates what string the user typed. It does not verify that the user owns that email inbox.
  - Because you never called `credential.user!.sendEmailVerification()` and never gated access behind `user.emailVerified`, an attacker can type `chancellor@alueducation.com` with any password, register an unverified account, and gain full staff access to mutate, dismiss, and delete campus incident reports.
  - To claim 6.0/6.0 here, you must send a verification email on registration and display an unverified email blocking banner until `user.reload()` confirms `user.emailVerified == true`.

---

### 3. Firebase CRUD Operations & Backend Workflow: 5.2 / 6.0 (-0.8 pts)
- **What worked:**
  - Clean separation between Firestore writes and subcollection audit logs (`incidents/{id}/timeline/{eventId}`).
  - Client-side sorting in Dart memory via `FirestoreService.getIncidentsStream()` to bypass Firestore composite index requirements.
  - Image resizing to 800x800 at quality 65 before network transmission.
- **Why points were docked:**
  - **Orphaned Subcollections and Storage Assets on Deletion:** In [firestore_service.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/services/firestore_service.dart#L123-L125), `deleteIncident(incidentId)` simply runs `_incidents.doc(incidentId).delete()`. In Cloud Firestore, deleting a parent document **does not delete its subcollections**. The `timeline/` entries remain orphaned in the database. Furthermore, the uploaded photo in Firebase Storage is never deleted, leaking storage quota.
  - **Firestore Document Bloat via Base64 Fallback:** In [storage_service.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/services/storage_service.dart#L64), when running on Web or encountering storage issues, you returned a raw Data URI (`data:image/jpeg;base64,...`), which gets written directly into the Firestore `imageUrl` field. Storing multi-kilobyte Base64 strings inside Firestore documents pollutes the database, wastes document read bandwidth, and risks violating Firestore's 1 MB document limit.

---

### 4. State Management, Architecture & Scalability: 7.2 / 8.0 (-0.8 pts)
- **What worked:**
  - Well-defined 4-layer architecture: Presentation, State Management (Providers), Services, Data Models.
  - Efficient separation of live data streams (`StreamBuilder`) from in-memory filtering (`IncidentProvider.filterList()`), avoiding duplicate network reads.
  - Documented napkin math capacity estimates for the ALU Kigali campus envelope (2,550 population, write concurrency, storage cost).
- **Why points were docked:**
  - **Direct Service Instantiation Bypassing DI:** In [create_incident_screen.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/screens/student/create_incident_screen.dart#L40), you wrote:
    ```dart
    final storage = StorageService();
    ```
    You configured `Provider<StorageService>` at the root in `main.dart`, yet here you bypassed the provider container entirely and created an ad-hoc instance.
  - **Zero Automated Provider Tests:** You have unit tests for validators and constants, but you have zero unit tests for `AuthProvider` or `IncidentProvider`. The actual state management logic is completely untested by automated mocks.

---

### 5. Feature Implementation & Functionality: 6.5 / 7.0 (-0.5 pts)
- **What worked:**
  - Full end-to-end incident lifecycle: creation, photo attachment, live triage, status update, resolution note logging.
  - Responsive search bar and 6 category filter chips with instant feedback.
  - Public campus feed vs personal "My Reports" view.
  - Dynamic status timeline stepper widget updating in real time.
- **Why points were docked:**
  - **Missing Category Filtering in Staff Triage:** Students can filter by category, but staff cannot. Staff triage only supports filtering by status (`Submitted`, `In Progress`, `Resolved`). If an electrician logs in, they cannot filter the queue to see only `Electricity` tickets.

---

### 6. Technical Explanation & Conceptual Understanding: 6.5 / 7.0 (-0.5 pts)
- **What worked:**
  - Video walkthrough covers emulator execution, VS Code architecture, and the Firebase Console across Auth, Firestore, and Storage.
  - Clear documentation of technical roadblocks, including the native Pigeon channel exception on Android and CanvasKit CORS issues.
- **Why points were docked:**
  - **Playing With Fire on Video Timing (9m 57s):** The rubric sets a strict ceiling of 10 minutes. Your video is 9 minutes 57 seconds. That is 3 seconds away from an automatic deduction or rejection. Trim your introductory silence and pause screens to leave a comfortable 30-second buffer.
  - **Conflating Regex with Auth Verification:** In the video and report, you claimed that domain checking satisfies institutional email verification. As an engineering facilitator, I must penalize the confusion between string parsing and cryptographic identity verification.

---

### 7. Code Quality & Maintainability: 4.2 / 5.0 (-0.8 pts)
- **What worked:**
  - Code passes `dart analyze` with 0 errors, 0 warnings, and 0 lints.
  - Highly modular widget breakdown with 11 custom widgets in `lib/widgets/`.
  - Immutable models with clean `copyWith()`, `toMap()`, and `fromFirestore()` factories.
- **Why points were docked:**
  - **Memory Leak in Staff Status Dialog:** In [staff_dashboard_screen.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/screens/staff/staff_dashboard_screen.dart#L32), you declared `final notesController = TextEditingController(...)` inside `_showStatusUpdateDialog()`. This controller is never disposed. Every time staff taps a card and opens the modal, a controller and listener leak in memory.
  - **Boilerplate in pubspec.yaml:** You left line 2 as `description: "A new Flutter project."`. This is a classic sign of rushed work.
  - **Unstable SDK Constraint:** In `pubspec.yaml`, you set `sdk: ^3.14.0-201.0.dev`. Pinning a student project to a pre-release dev channel SDK causes compatibility warnings and build failures for evaluators running stable Flutter SDKs.

---

### 8. Report Quality & Technical Reasoning: 4.3 / 5.0 (-0.7 pts)
- **What worked:**
  - Exceptional depth: 17 pages covering capacity math, security audits, WCAG accessibility, and IEEE references.
  - High-resolution SVG diagrams and system architecture schematics.
- **Why points were docked:**
  - **Double File Extension (`.docx.pdf`):** Submitting a file titled `ErioluwaOlowoyo_Assignment2.docx.pdf` looks amateurish. It tells the facilitator you opened Word, hit Save As PDF, and did not bother to clean up the filename before uploading to Canvas.
  - **Test Suite Desynchronization:** In Section 7.1 of your report, the terminal block shows 8 tests passing across two files. But your actual repository contains three test files (`validators_test.dart`, `widget_test.dart`, `user_model_test.dart`). The report was not updated after adding `user_model_test.dart`.
  - **Misnamed Test File:** `test/widget_test.dart` contains zero widget tests. It only contains unit tests for string parsers. Calling it `widget_test.dart` is misleading.

---

### 9. Product Thinking, Originality & Critical Reasoning: 4.6 / 5.0 (-0.4 pts)
- **What worked:**
  - Practical grounding in real ALU Bumbogo campus infrastructure (Block A, Block B Room 204, Library Study Hall).
  - Introduction of a dedicated `Dismissed` state to prevent duplicate or malicious reports from distorting facilities metrics.
  - Clear separation between public visibility (transparency) and personal reporting history (privacy).
- **Why points were docked:**
  - **No Upvoting or Duplicate Merging Mechanism:** While the public campus feed allows students to see open tickets, there is no way for a student to tap "I also have this issue" (+1 upvote). If five students experience a water outage in Residence Block 1, five separate tickets are logged. The app forces staff to manually dismiss duplicates rather than aggregating community signal.

---

## Code Refactoring and Remediation Plan

To elevate this codebase from an 88% student submission to a 100% production-ready system, implement the following four surgical fixes:

### 1. Fix the Memory Leak in Staff Status Dialog
**File:** [lib/screens/staff/staff_dashboard_screen.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/screens/staff/staff_dashboard_screen.dart#L26-L120)

Extract the dialog body into a dedicated `StatefulWidget` so the controller is properly disposed:

```dart
class _StatusUpdateDialog extends StatefulWidget {
  final IncidentModel incident;
  const _StatusUpdateDialog({required this.incident});

  @override
  State<_StatusUpdateDialog> createState() => _StatusUpdateDialogState();
}

class _StatusUpdateDialogState extends State<_StatusUpdateDialog> {
  late IncidentStatus _newStatus;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _newStatus = widget.incident.status;
    _notesController = TextEditingController(text: widget.incident.staffNotes ?? '');
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final incidentProvider = context.read<IncidentProvider>();
    final staffUser = context.read<AuthProvider>().currentUser;

    return AlertDialog(
      title: const Text('Update Incident Status'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.incident.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            DropdownButtonFormField<IncidentStatus>(
              initialValue: _newStatus,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: IncidentStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.displayName))).toList(),
              onChanged: (val) => val != null ? setState(() => _newStatus = val) : null,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'e.g. Plumbing contractor assigned. Work underway.',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            await incidentProvider.updateStatus(
              incidentId: widget.incident.id,
              newStatus: _newStatus,
              staffName: staffUser?.fullName ?? 'Campus Staff',
              staffNotes: _notesController.text.trim(),
            );
          },
          child: const Text('Save Update'),
        ),
      ],
    );
  }
}
```

---

### 2. Implement Enforced Firebase Email Verification
**File:** [lib/services/auth_service.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/services/auth_service.dart#L62-L86)

Send a verification link immediately upon registration and block unverified sign-ins:

```dart
// Inside AuthService.register:
final credential = await _auth.createUserWithEmailAndPassword(
  email: normalizedEmail,
  password: password.trim(),
);

// Trigger authentic Firebase verification email
await credential.user!.sendEmailVerification();
```

Inside `AuthGate` in [main.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/main.dart#L91-L101):
```dart
if (!authProvider.isAuthenticated) {
  return const LoginScreen();
}

// Block unverified email/password accounts
final firebaseUser = FirebaseAuth.instance.currentUser;
if (firebaseUser != null && !firebaseUser.emailVerified && firebaseUser.providerData.any((p) => p.providerId == 'password')) {
  return const EmailVerificationPendingScreen();
}
```

---

### 3. Preserve Navigation State with IndexedStack
**File:** [lib/screens/student/student_home_screen.dart](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/lib/screens/student/student_home_screen.dart#L30-L37)

Replace raw page recreation with `IndexedStack`:

```dart
body: IndexedStack(
  index: _currentIndex,
  children: const [
    _StudentDashboardTab(),
    MyReportsScreen(),
    ProfileScreen(),
  ],
),
```

---

### 4. Sanitize pubspec.yaml and SDK Constraints
**File:** [pubspec.yaml](file:///C:/Users/HP/Flutter Projects/Formative_assignment2/pubspec.yaml#L2-L23)

```yaml
name: campus_care
description: "ALU CampusCare - Cross-platform incident reporting system with role-based access control for African Leadership University."
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: '>=3.4.0 <4.0.0'
```

---

## Prioritized Action Plan Before Final Grading Submission

1. **Clean up the submission filename:** Rename `ErioluwaOlowoyo_Assignment2.docx.pdf` to `ErioluwaOlowoyo_Assignment2.pdf`. Get rid of the double extension immediately.
2. **Implement genuine `sendEmailVerification()`:** Add the verification screen so you can truthfully defend the email verification requirement in the rubric.
3. **Fix the controller memory leak in `staff_dashboard_screen.dart`:** Wrap the dialog in a `StatefulWidget` and dispose the controller.
4. **Wire up category filtering on the staff triage dashboard:** Allow facilities technicians to filter by their operational category.
5. **Add genuine widget tests:** Rename or augment `test/widget_test.dart` with actual `testWidgets()` verifying that status badges render the correct colors and text.
