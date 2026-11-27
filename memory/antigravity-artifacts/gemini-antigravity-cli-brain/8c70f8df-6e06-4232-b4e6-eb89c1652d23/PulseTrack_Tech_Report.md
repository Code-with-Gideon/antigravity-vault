# PulseTrack — Technical Report

## 1. Introduction
This report outlines the primary technical challenges faced during the development of the PulseTrack SLA task tracker and the architectural decisions we made to resolve them. Building a 10-screen application with complex business logic in under four days required aggressive scoping, a strict Git workflow, and pragmatic technology choices.

## 2. Challenge: Building a Dynamic, Explainable SLA Engine
**The Problem:** 
Standard task trackers use flat deadlines. We needed an SLA system that understood that a high-priority task with 2 days left is "At Risk," while a low-priority task with 2 days left might still be "On Track." Hardcoding these rules would make the app brittle, and running heavy date-math inside widget build methods would destroy UI performance.

**The Solution:**
We abstracted all status calculations into a standalone deterministic rule engine (`logic/sla_engine.dart`). The engine evaluates a strict hierarchy of conditions:
1. Is it completed or blocked?
2. Is the current time past the due date?
3. What percentage of the allotted time window has elapsed? `(now - createdAt) / (dueDate - createdAt)`

We introduced priority-weighted thresholds (e.g., Critical tasks trigger the "At Risk" state when 50% of the window is gone, while Low priority tasks wait until 80%). Because this logic is entirely decoupled from the UI, we were able to write unit tests for the engine (`test/sla_engine_test.dart`) to prove it works before connecting it to a single screen.

## 3. Challenge: State Management Overhead and Prop-Drilling
**The Problem:**
Our SLA engine meant that a task's status could change simply because time passed or because a user adjusted the global SLA threshold. Passing this state manually down the widget tree via `setState` led to massive prop-drilling. Updating a threshold on the settings screen required rebuilding the entire navigation stack just to update the badges on the Task List.

**The Solution:**
We implemented the `provider` package utilizing `ChangeNotifier`. We created a central `AppState` that holds the task list, the current user, and the global SLA settings. 
Instead of passing data through constructors, screens use `context.watch<AppState>()` to listen for changes. When a user drags the SLA threshold slider, the provider calls `notifyListeners()`, and every SLA badge across the app updates instantly in real-time without layout thrashing.

## 4. Challenge: Data Persistence Strategy
**The Problem:**
We needed data to survive app restarts. Our initial thought was to serialize the task list to a JSON string and store it in `shared_preferences`. However, our Insights screen requires aggregating tasks by assignee and grouping them by SLA status. Pulling a massive JSON blob, deserializing it, and running manual filters in Dart memory on every screen load was highly inefficient.

**The Solution:**
We split our persistence strategy based on data shape. 
For relational, filterable data (Tasks, Members, Activity Logs), we used `sqflite`. This allowed us to write native SQL queries to handle sorting, filtering, and aggregation at the database level before it ever hit Dart memory. 
For flat, single-value data (the currently signed-in user ID), we used `shared_preferences`. Using the right tool for the specific data shape kept screen load times minimal.

## 5. Challenge: Concurrent Development and Merge Conflicts
**The Problem:**
Three developers building 10 screens simultaneously over three days is a recipe for catastrophic Git merge conflicts, especially in core files like `main.dart` or the router.

**The Solution:**
We adopted a rigid "one file, one owner" policy. On day one, Robert built and froze the structural skeleton (models, routes, theme, database helper). Once the `main` branch had a stable foundation, nobody was allowed to edit a file they did not explicitly own. 
If Gideon needed a change to a shared widget owned by Admire, he had to request it rather than editing it himself. This enforced strict modularity and allowed us to merge feature branches into main with zero conflict resolution overhead.
