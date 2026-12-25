# FocusFlow

**A focus app for university students: list your tasks, tell it how much time you have, and focus on what fits.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.13.4-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey)
![Status](https://img.shields.io/badge/status-in%20development-orange)

---

## Table of Contents

- [About the Project](#about-the-project)
- [Problem](#problem)
- [Solution](#solution)
- [Features](#features)
- [How the Time Plan Works](#how-the-time-plan-works)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Running Tests](#running-tests)
- [Tech Stack](#tech-stack)
- [Roadmap](#roadmap)

---

## About the Project

FocusFlow is a mobile app built with Flutter. It does two things: it keeps a **list of tasks**, and it runs a **focus timer** on them. It answers one question: **"Which tasks can I finish with the time I have?"**

### Target Users

University students with many small assignments who have short free gaps between classes.

---

## Problem

- Students have many tasks but do not know which ones fit a short free gap.
- A to-do list shows tasks, but not how many of them can be done in 30 or 60 minutes.
- It is hard to stay focused and to know when a task is really done.

## Solution

The student enters each task with a deadline and an estimated time. When they have free time, they pick 15, 30, 60 or 120 minutes. FocusFlow plans **every task that fits together** in that time. The student then focuses on each task with a timer.

---

## Features

### Task List
- Add a task with a title, a course name, a deadline and an estimated time (5 to 240 minutes).
- Edit, delete, or tick / untick a task.
- Filter: **All**, **Pending**, **Completed**.
- Sorted by nearest deadline, then shorter task first.
- A task is **overdue** only after its deadline day has passed. A completed task is never overdue.

### Plan for My Time
- Pick 15, 30, 60 or 120 minutes.
- FocusFlow lists every pending task that fits together in that time.
- Skip a task to remove it. The plan refills the free time with the next task.
- If nothing fits, the app shows an empty message.

### Focus Timer
- Start focus on a task. The timer length is the task's estimated time.
- Pause, Resume and Finish. Paused time is not counted.
- Only one session at a time. A completed task cannot be started.
- When you press Finish, or the timer reaches 00:00, the app asks **"Did you finish?"**
  - **Yes**: the task is completed.
  - **No**: the task stays pending.
  - Both answers go back to the Task List.

---

## How the Time Plan Works

The plan uses simple rules, not AI:

1. Take all pending tasks, sorted by nearest deadline (overdue first), then shorter task first.
2. Skip the tasks the student skipped.
3. If a task fits in the time left, add it and subtract its time.
4. Keep going until no more tasks fit.

**Example:** 60 minutes, with pending tasks of 20, 30 and 60 minutes. The plan is the 20 and 30 minute tasks (50 minutes total). The 60 minute task does not fit in the 10 minutes left.

---

## Architecture

```
┌──────────────────────────────┐
│         UI Layer             │  Flutter screens (planned)
├──────────────────────────────┤
│       Service Layer          │  All logic and input checks
├──────────────────────────────┤
│        Model Layer           │  Data only
└──────────────────────────────┘
```

- **Model layer**: data classes only, with no logic.
- **Service layer**: all the logic. Bad input throws a clear error, such as `Please enter a task title`.
- **UI layer**: planned. Screens will call the services.

| Model | Data |
|---|---|
| `StudentTask` | title, course name, deadline, estimated minutes, status, completed time |
| `FocusSession` | task, planned seconds, elapsed seconds, status (running / paused / ended) |
| `FocusPlan` | available minutes, planned tasks, total minutes |

| Service | Responsibility |
|---|---|
| `TaskService` | Create, edit, tick, delete, list, filter, overdue check |
| `RecommendationService` | Plans the tasks that fit the chosen time |
| `FocusService` | Start, pause, resume, finish, "Did you finish?" |

Data is stored in memory for now.

---

## Project Structure

```
focusflow/
├── lib/
│   ├── model/
│   │   ├── student_task.dart
│   │   ├── focus_session.dart
│   │   └── focus_plan.dart
│   └── service/
│       ├── task_service.dart
│       ├── recommendation_service.dart
│       └── focus_service.dart
├── test/
│   ├── task_service_test.dart
│   ├── recommendation_service_test.dart
│   └── focus_service_test.dart
├── android/
├── ios/
└── pubspec.yaml
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart `^3.13.4`
- Android Studio or Xcode, for an emulator or simulator

### Installation

```bash
git clone https://github.com/Sereyrathanak/FocusFlow-
cd focusflow
flutter pub get
```

---

## Running Tests

The unit tests are in `test/`. Run all of them:

```bash
flutter test -r expanded
```

Run one file:

```bash
flutter test test/task_service_test.dart -r expanded
flutter test test/recommendation_service_test.dart -r expanded
flutter test test/focus_service_test.dart -r expanded
```

---

## Tech Stack

| Category | Technology |
|---|---|
| Framework | Flutter |
| Language | Dart |
| Testing | `flutter_test` |

---