# PulseTrack — Project & SLA Task Tracker

**Team Members:** Gideon, Admire, Robert
**Repository:** [GitHub - RobertNiyonkuru98/pulsetrack_14](https://github.com/RobertNiyonkuru98/pulsetrack_14)

## 1. Project Overview
PulseTrack is a specialized project and SLA task tracker built for small software teams. Unlike generic to-do lists, PulseTrack’s core value proposition is SLA visibility: it immediately identifies tasks that are about to breach their deadlines based on priority-weighted thresholds. 

## 2. What We Built
We delivered a 10-screen Flutter application that exceeds the 6-screen baseline requirement. The application runs entirely on device, utilizing SQLite for structured data persistence and Provider for reactive state management.

**Key Features:**
*   **Explainable SLA Engine:** Tasks are automatically graded as On Track, At Risk, Overdue, or Completed. The app explicitly shows *why* a status was assigned based on time elapsed and task priority.
*   **Live SLA Thresholds:** A dedicated settings screen allows users to adjust the "At Risk" threshold slider in real-time, instantly updating task badges across the entire application.
*   **Project Health Score:** A dynamic metric (0-100) computed from the current SLA mix of all tasks, displayed via a custom ring gauge on the Dashboard.
*   **Relational Persistence:** SQLite handles complex queries and aggregations for the Insights screen, while SharedPreferences manages the lightweight active user session.

## 3. Application Structure
We adopted a feature-by-folder architectural approach to keep the codebase modular and prevent merge conflicts during concurrent development.

```text
lib/
├── data/       # SQLite database helper, repositories, and data models (Task, Member, SLA Status)
├── logic/      # Core business logic (SLA Engine, Health Score calculator)
├── screens/    # The 10 main application views
├── state/      # Provider state management (AppState)
├── theme/      # Centralized design tokens (AppColors, AppTheme)
└── widgets/    # Reusable UI components (TaskTile, SlaBadge, KpiCard)
```

## 4. Screenshots
*(Gideon: Insert screenshots below before exporting to PDF)*

**1. Dashboard & Project Health**
[ INSERT DASHBOARD SCREENSHOT HERE ]

**2. Task List (Filtered by SLA)**
[ INSERT TASK LIST SCREENSHOT HERE ]

**3. Task Creation Form**
[ INSERT TASK FORM SCREENSHOT HERE ]

**4. Task Details (Explainable SLA)**
[ INSERT TASK DETAILS SCREENSHOT HERE ]
