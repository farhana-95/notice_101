# Notice 101

A single-screen notice board. Unread notices stand out, tapping a notice expands it in place and marks it read instantly, and a failed save rolls back with a Retry snackbar. English and Bangla, light and dark.

## How to run

```bash
flutter create . --org com.example --project-name notice_101   # generates android/ios/etc. (keeps lib/ and pubspec as they are)
rm -f test/widget_test.dart                                      # default template test references a removed widget
flutter pub get
dart run build_runner build --delete-conflicting-outputs         # freezed, json_serializable, riverpod_generator
flutter analyze && dart format .
flutter run
```

Generated `*.g.dart` / `*.freezed.dart` files are **not** git-ignored, so commit them after the first build and reviewers can run the app without code generation.

## Verifying the states

| State | How |
|---|---|
| Loading | Launch the app: skeletons stay for the full 5 s (`MockNoticesAdapter.loadLatency`). |
| Empty | Set `"notices": []` in `assets/data/notices.json` and relaunch. |
| Error | Overflow menu (⋮) → **Fail next load**, then pull to refresh or relaunch. Tap **Retry** to recover. |
| Rollback | Overflow menu → **Fail next save**, then open an unread notice or tap **Mark all read**. The item turns unread again and a snackbar offers Retry. |
| Unread empty | Mark everything read, then select the **Unread** chip: "You're all caught up". |

The debug switches only appear in debug builds. The API is an in-app mock, so toggling the device's internet does not affect it; the "Fail next load" switch stands in for that.

## Architecture

```
lib/
  app/                 MaterialApp.router + go_router
  core/                theme (light/dark, spacing tokens), debug FailureSwitch
  features/notices/
    domain/            Notice (freezed), NoticeFilter, NoticesRepository (contract + provider)
    data/              Dio mock adapter, local storage, repository implementation
    presentation/      screen, widgets, Riverpod controller and UI state
  main.dart            composition root
```

## Key decisions

- **Screens never import the data layer.** `noticesRepositoryProvider` lives in `domain` and throws by default; `main.dart` overrides it with the Dio-backed implementation.
- **Dio mock adapter** serves all four endpoints from `assets/data/notices.json` after a 5 s delay and holds read flags in memory. The repository also persists read ids in `shared_preferences` and overlays them on every fetch, so state survives restarts.
- **Optimistic updates live in one `AsyncNotifier`.** `markRead` / `markAllRead` update state first, call the repository, and roll back only the affected ids on failure. They return `bool`; the UI turns `false` into the Retry snackbar. A per-id in-flight set plus the already-read check protects against double taps.
- **Filtering is client-side** (`NoticeFilter.matches`), so the Unread list and badge update the moment a notice is read.
- **Unread is not colour-only:** bold title + a "New" text label; read items fade to 60% opacity.
- **Timestamps:** the mock `server_time` is used to shift `published_at` onto the device clock, so "2 h ago" stays correct.
- **One model, no DTO:** `Notice` is a freezed class with `fromJson` (snake_case via `build.yaml`) to avoid a duplicate DTO layer for a small feature.
- No hard-coded user text (`easy_localization`), and all colours and spacing come from the theme.

## What I cut

- Swipe to mark read/unread, and attachment chips (optional bonus items).
- Unit/widget tests.
- The mock's `?filter=unread` endpoint exists but the app does not call it, because filtering is local.

## With more time

- Controller and repository tests (rollback, double-tap, restart persistence) and golden tests for the three states.
- Swipe actions with undo, and attachment chips.
- A real repository swap behind the same interface, with proper failure types instead of a catch-all.
- Persist the chosen language and selected filter.

## AI usage log

All prompts are listed one by one in [`docs/ai_prompts.md`](docs/ai_prompts.md).
