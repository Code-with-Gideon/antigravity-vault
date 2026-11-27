# Score Ace Production Observability & Support Architecture

When you move from an MVP to a production environment (especially in B2B EdTech where lost exams or graded errors are catastrophic), printing logs to a terminal or a random `.txt` file is a nightmare. 

If a teacher reports, *"The grading failed,"* you need to know exactly what happened without clicking through 5 different unorganized log files.

Here is what a true **Production-Ready Support & Logging Architecture** looks like for your React/FastAPI stack.

## 1. Architectural Diagram

```mermaid
flowchart TD
    %% Define User and Frontend
    User([Teacher / User]) --> Frontend

    subgraph "Frontend (React)"
        Frontend[Score Ace Web App]
        ReactLogger[Frontend Logger]
        Frontend --> ReactLogger
    end

    %% Define Backend
    subgraph "Backend (FastAPI)"
        API[FastAPI Gateway]
        Worker[Celery/Background Workers]
        DB[(PostgreSQL)]
        BackendLogger[Structured JSON Logger]
        
        API --> BackendLogger
        Worker --> BackendLogger
        API --> DB
        API -. triggers .-> Worker
    end

    Frontend -- "API Requests (with Correlation-ID)" --> API

    %% Define Observability & Support
    subgraph "Centralized Observability Stack (e.g., Datadog / ELK / AWS CloudWatch)"
        LogAggregator[Log Aggregator]
        Monitor[Monitoring & Alerting]
        Dashboard[Support Dashboard]
        
        LogAggregator --> Monitor
        LogAggregator --> Dashboard
    end

    subgraph "Support / Incident Response"
        Sentry[Sentry (Error Tracking)]
        Slack[Slack Alerts]
        Zendesk[Zendesk/Ticketing]
    end

    %% Connections to Observability
    ReactLogger -- "Pushes Errors" --> Sentry
    BackendLogger -- "Pushes Logs" --> LogAggregator
    BackendLogger -- "Pushes Exceptions" --> Sentry

    Monitor -- "Critical Error" --> Slack
    Sentry -- "Creates Ticket" --> Zendesk
```

---

## 2. The 4 Pillars of Production Logging

To prevent your logs from looking like an unorganized mess, you must implement these four rules in your codebase:

### A. Structured Logging (JSON)
Never log plain text. Plain text requires messy regex to search. Instead, configure FastAPI and React to log in **JSON format**. 
* **Bad:** `[INFO] User 123 uploaded an exam at 12:00 PM.`
* **Good:** `{"level": "INFO", "event": "exam_uploaded", "user_id": 123, "timestamp": "2026-08-16T12:00:00Z"}`
* **Why:** When you use a centralized logging tool, you can instantly filter by `user_id == 123` across the entire system.

### B. The "Correlation ID" (Crucial for Multiple Logs)
When a teacher clicks "Grade Exam" on the React frontend, the frontend should generate a unique string (e.g., `req-7a9b2`). It sends this in the header of the API request to FastAPI. 
FastAPI attaches `req-7a9b2` to every single log it produces while processing that specific exam.
* **Why:** If the system crashes, you just search `req-7a9b2` in your central log viewer. You will see the exact frontend button click, the FastAPI route hitting the database, and the AI worker crashing, all in perfect chronological order.

### C. Centralized Aggregation
You cannot SSH into servers to read logs in production. All logs from React, FastAPI, your AI grading workers, and your database must stream to a single centralized platform.
* **Recommended Tools:** **Datadog** (Expensive but best), **AWS CloudWatch** (if hosted on AWS), or **Axiom / Better Stack** (Great for startups).

### D. Strict Log Levels
* **DEBUG:** Tracing variables (Turned off in production).
* **INFO:** Normal system events (User logged in, Exam graded successfully).
* **WARN:** Something unexpected happened, but the system recovered (e.g., AI took too long to respond, so we retried).
* **ERROR:** A failure occurred (e.g., Exam grading crashed, Database disconnected). **Errors trigger alerts.**

---

## 3. How the Support System Connects

A random feature is just a "Contact Us" form. A production-ready support system is **proactive**.

1. **Sentry (Error Tracking):** Integrate Sentry into React and FastAPI. When a teacher's app crashes because of a Javascript error, or FastAPI throws a 500 error, Sentry automatically catches the exact line of code that broke and grabs the user's environment data (Browser, OS).
2. **Alerting:** If it is a critical ERROR (e.g., Database down), Sentry pings your engineering team's Slack channel instantly.
3. **Ticketing (Zendesk / Jira Service Desk):** When a teacher submits a support ticket ("My exam didn't grade"), your support dashboard should automatically link their email to the Sentry errors and the logs containing their `user_id`. You know exactly what broke before they even finish typing the email.
