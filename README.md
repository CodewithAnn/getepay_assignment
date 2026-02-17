# Task Manager (Flutter Todo App)

A modern, offline-first task management app built with Flutter. It supports creating, editing, filtering, completing, and deleting tasks with local persistence using Hive.

## Screenshots

<div align="center">
  <img src="assets/screenshots/Screenshot_1771364437.png" width="220"/>
  <img src="assets/screenshots/Screenshot_1771364450.png" width="220"/>
  <img src="assets/screenshots/Screenshot_1771364454.png" width="220"/>
  <img src="assets/screenshots/Screenshot_1771364461.png" width="220"/>
</div>

## Overview

This project follows a layered architecture with BLoC for presentation state management and Hive for local data storage.

- App title: `Task Manager`
- Theme: Dark mode only (`ThemeMode.dark`)
- Storage: On-device persistent storage (Hive)
- State management: `flutter_bloc`

## Features

### Task Management

- Create new tasks with title, optional description, due date, and completion state
- Edit existing tasks
- Delete tasks from detail sheet
- Swipe-to-delete from task list with confirmation dialog
- Toggle completion directly from list item checkbox
- Toggle completion from detail sheet

### Task Views and Filtering

- Filter tasks by:
  - `All`
  - `Pending`
  - `Completed`
- Live task counters on filter chips
- Empty state UI when no tasks are available

### Status and Date Handling

- Due date selection with date picker
- Task status badges:
  - `Done`
  - `Pending`
  - `Overdue`
- Overdue logic compares task due date against current day and excludes completed tasks
- Formatted dates using `intl`

### UX/UI

- Material 3 dark theme
- Gradient large app bar
- Modal bottom sheet for task details/actions
- Animated route transition for add-task screen
- Responsive layout using constrained max widths for larger screens

## Tech Stack

### Core

- Flutter (Dart)
- Material 3

### State Management

- `flutter_bloc` for event-driven UI state
- `equatable` for value equality in events/state

### Local Persistence

- `hive`
- `hive_flutter`
- `hive_generator` + `build_runner` for model adapter generation

### Utilities

- `uuid` for task IDs
- `intl` for date formatting
- `rxdart` (`BehaviorSubject`) for reactive form fields in upsert screen

## Architecture

The app is organized into layers:

- `lib/data`
  - `model/task_model.dart`: Hive task entity
  - `repositories/task_repository.dart`: data access and sorting
- `lib/presentation`
  - `bloc/`: task events, state, and business logic
  - `screens/`: list, details sheet, and add/edit screens
  - `widgets/task_tile.dart`: reusable task row UI and interactions
- `lib/core`
  - `constant/app_const.dart`: shared constants (Hive box name)

## Project Structure

```text
lib/
  core/
    constant/
      app_const.dart
  data/
    model/
      task_model.dart
      task_model.g.dart
    repositories/
      task_repository.dart
  presentation/
    bloc/
      tasks_bloc.dart
      tasks_event.dart
      tasks_state.dart
    screens/
      task_list_screen.dart
      task_details_screen.dart
      upsert_task_screen.dart
    widgets/
      task_tile.dart
  main.dart
```

## Data Model

`TaskModel` fields:

- `id` (`String`)
- `title` (`String`)
- `description` (`String`)
- `dueDateMillis` (`int`)
- `isCompleted` (`bool`)
- `createdAtMillis` (`int`)

Dates are stored as epoch milliseconds for Hive simplicity.

## Getting Started

## Prerequisites

- Flutter SDK installed
- Dart SDK (bundled with Flutter)
- Android Studio / VS Code / Xcode (depending on target platform)

## Install Dependencies

```bash
flutter pub get
```

## Generate Hive Adapter (if model changes)

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Run the App

```bash
flutter run
```

## Build Release

```bash
flutter build apk
```

(Use other Flutter build targets as needed: ios, web, windows, macos, linux.)

## Current Notes

- The app uses a dark-only theme by design.
- The default `test/widget_test.dart` is still Flutter template boilerplate and does not reflect the current app entry (`TaskApp`).

## Dependencies (from pubspec)

- `flutter_bloc`
- `hive`
- `hive_flutter`
- `intl`
- `uuid`
- `equatable`
- `rxdart`
- `cupertino_icons`

Dev dependencies:

- `flutter_test`
- `flutter_lints`
- `build_runner`
- `hive_generator`

