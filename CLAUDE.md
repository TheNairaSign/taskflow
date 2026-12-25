# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

TaskFlow is a Flutter task-management app for small teams, built as a skills assessment. The Dart package name is `task_flow` (imports are `package:task_flow/...`), although the repo directory is `taskflow`.

## Commands

```bash
flutter pub get
flutter run
flutter analyze
flutter test
flutter test test/widget_test.dart --plain-name "splash leads to login when signed out"   # single test
flutter build apk    # release is signed with the debug key; no release signing is configured
```

Running `flutter` commands with a newer SDK (seen with 3.47.1) adds an `analyzer: exclude` block to `analysis_options.yaml`. Check `git status` afterwards and don't include that in unrelated commits.

Widget tests must call `SharedPreferences.setMockInitialValues` before `getInstance()`, or they hang.

## Architecture

State is `provider` with `ChangeNotifier`s, all registered at the root in `lib/main.dart`. Screens read them with `Provider.of` / `Consumer`.

**Data is in-memory mock data, despite the README's "REST API-driven" description.** `TaskProvider.fetchTasks()` and `TeamProvider.fetchTeams()` populate hardcoded lists, and task changes are lost on restart. `lib/api/api_service.dart` (jsonplaceholder `/todos`) is not referenced anywhere. Only auth state (`isAuthenticated`, `username`, `email`) persists, through the `SharedPreferences` instance created in `main()` and injected via `MyApp` into `AuthProvider`. Login is mocked: any non-empty email and password is accepted.

**Navigation**
- `SplashScreen` waits 3 seconds, then replaces itself with `DashboardScreen` or `LoginScreen` depending on `AuthProvider.isAuthenticated`. Changes to auth state do not redirect on their own; login and logout navigate explicitly.
- `DashboardScreen` is the shell for the four bottom tabs (dashboard content, schedule, teams, profile). The selected tab lives in `NavigationProvider`, so a pushed screen can switch tabs by calling `setIndex` and popping, as `AllTasksScreen` does. The index is not reset on logout.
- Push screens with `AppPageRoute` (`lib/routes/`) for the shared slide/fade transition. `/login` is the only named route, used for logout.

**Task model**
- `Task.status` is a nullable string: `'pending'`, `'in_progress'` or `'completed'`, with null displayed as pending. JSON only carries a `completed` boolean, and the edit form only has a completed toggle, so both turn `in_progress` into `pending`.
- There is no `copyWith`. Code that updates a task rebuilds the whole `Task` (see `schedule_timeline_item.dart`, `Task.withId` and the form's `_submit`), so a new field must be added at each of those sites.
- The task form builds new tasks with a null `id`; `TaskProvider.createTask` assigns the ID. `updateTask` and `deleteTask` match on it.
- Tasks link to teams by `teamId`, matching the string ids in `TeamProvider` (`engineering`, `marketing`, `product`).

**UI conventions**
- Use Flutter's built-in `Icons`. `eva_icons_flutter` and `ionicons` were removed because they extend `IconData`, now a `final` class, and don't compile on current Flutter.
- Light and dark `ThemeData` are defined in `main.dart` and follow the system setting. Take colors from `Theme.of(context).colorScheme`.
- Success feedback uses `showFlushbar`, a top-level function at the bottom of `create_update_task_screen.dart`.
