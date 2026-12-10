# Notice 101

A single-screen notice board. Unread notices stand out, tapping a notice expands it in place and
marks it read instantly, and a failed save rolls back with a Retry snackbar. English and Bangla,
light and dark.

## How to run

```bash
flutter create . --org com.example --project-name notice_101   # generates android/ios/etc. (keeps lib/ and pubspec as they are)
rm -f test/widget_test.dart                                      # default template test references a removed widget
flutter pub get
dart run build_runner build --delete-conflicting-outputs         # freezed, json_serializable, riverpod_generator
flutter analyze && dart format .
flutter run
```

## Verifying the states

| State        | How                                                                                                                                                                                  |
|--------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Loading      | Launch the app: skeletons stay for the full 5 s. Loading state also shown during `Show empty List` and `Show notices again` on the overflow menu (⋮) at the top right of the screen. |
| Empty        | Empty state is handled in the notice screen but to test manually, added `Show empty list` in the overflow menu (⋮).                                                                  |
| Error        | Overflow menu (⋮) → **Fail next load**, then pull to refresh or relaunch. Tap **Retry** to recover.                                                                                  |
| Rollback     | Overflow menu → **Fail next save**, then open an unread notice or tap **Mark all read**. The item turns unread again and a snackbar offers Retry.                                    |
| Unread empty | Mark everything read, then select the **Unread** chip: "You're all caught up".                                                                                                       |

The debug switches only appear in debug builds.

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

- **Clean layers.** Each feature has `data`, `domain` and `presentation` folders. Screens only talk
  to the repository interface in `domain`, never to the data layer. `main.dart` is the only place
  that connects the two.
- **Mock API through Dio.** A Dio adapter answers the API calls from `assets/data/notices.json`.
  Loading takes 5 seconds, saving takes 0.5 seconds.
- **Read state survives restarts.** The repository saves each notice's read or unread choice in
  `shared_preferences` and applies it on every load.
- **Instant updates with rollback.** One controller updates the screen first, then saves. If the
  save fails, only that notice goes back and a snackbar offers Retry. Taps are ignored while a save
  is in progress, so double taps do nothing.
- **Unread is clear without colour.** Unread notices have a bold title and a "New" label. Read
  notices fade.
- **Filtering happens in the app.** The Unread list and badge update the moment a notice is read.
- **Error state follows the real connection.** The app listens to connectivity, so turning the
  internet off shows the error screen straight away, and Retry loads again.
- **Demo helpers (debug builds only).** The ⋮ menu can fail the next load or save once, and can show
  an empty list.
- **Theme and text.** All text goes through `easy_localization` (English and Bangla), and colours
  and spacing come from the theme (light and dark).

## What I cut

- **Full test coverage.** Tests cover only the controller: optimistic update, rollback on a failed
  save, and double taps. The repository, mock API and screens are untested.
- **Unused endpoint.** The mock supports `GET /notices?filter=unread`, but the app filters locally
  and doesn't call it.

Everything in the brief's must-have list and all three bonus features are done: category filter
chips, swipe to mark read or unread with undo, and the attachment chip.

## With more time

- Test the repository (read state kept after a restart) and add widget tests for the loading, empty
  and error states.
- Retry the load automatically when the connection returns, instead of waiting for the Retry tap.
- Remember the chosen language and filter between launches.
- Use specific error types, such as offline and server error, instead of one general failure.

## AI usage log

All prompts are listed one by one in [`docs/ai_prompts.md`](docs/ai_prompts.md).

## Screenshots

| Notice Screen                                  | Notice opened                                        | Save failed (rollback)                                 |
|------------------------------------------------|------------------------------------------------------|--------------------------------------------------------|
| ![Notices](docs/screenshots/Notice_screen.jpg) | ![Opened](docs/screenshots/Open_notice_on_place.jpg) | ![Rollback](docs/screenshots/save_fail_with_retry.jpg) |

| Read with undo                               | Unread with undo                                 | All caught up                                               |
|----------------------------------------------|--------------------------------------------------|-------------------------------------------------------------|
| ![Read](docs/screenshots/marked_as_read.jpg) | ![Unread](docs/screenshots/marked_as_unread.jpg) | ![All caught up](docs/screenshots/all_caught_up_screen.jpg) |

| Loading                                        | Empty                                       | Error                                      | In Bangla                              |
|------------------------------------------------|---------------------------------------------|--------------------------------------------|----------------------------------------|
| ![Loading](docs/screenshots/Loading_state.jpg) | ![Empty](docs/screenshots/empty_screen.jpg) | ![Error](docs/screenshots/error_state.jpg) | ![Bangla](docs/screenshots/bangla.jpg) |

## Screen recording

- [Demo Video] (https://drive.google.com/file/d/15KQ_61YPQCYjE5fmmBQYWw4oDw8AC73G/view?usp=sharing)