# AI prompts

## Prompt 1

> I have attached the Notice 101 assessment brief (Assessment_Brief.pdf). Implement it end to end
> and check the following requirements.
>
> Requirements:
> - Follow the brief's "Stack and rules" and "Deliverables" strictly: Flutter with Dart 3,
    `flutter_riverpod` with `riverpod_annotation`, `go_router`, `dio`, `freezed`,
    `easy_localization`, and per-feature folders `features/<name>/{data,domain,presentation}` where
    screens never import the data layer.
> - Use clean architecture with clear module boundaries and a single composition root.
> - Cover every must-have, mock API behind a Dio adapter must have a 5-second delay to show loading,
    All/Unread filter chips with an unread badge, pull to refresh, optimistic mark-as-read and Mark
    all read with rollback, double-tap protection, in-place expansion, and read state that survives
    when restarted.
> - Implement the Loading, Empty and Error states, a debug switch that fails the next load or save
    once, English and Bangla, colors and spacing taken from the given theme.
> - Keep the code readable, scalable and minimal, with no unnecessary abstractions or extra features
    and add comments for documentation.
> - Deliver it as a git history of at least five meaningful commits to separate the code step by
    step, with a README covering how to run, key decisions, what was cut and next steps.

**Outcome:** Full project with six commits, mock data of 12 bilingual notices, and a README.

## Prompt 2: Save-failure debug switch bug

**Goal:** Make "Fail next save" apply only to the next save the user triggers.

**Prompt:**

> After testing on my phone, the "Fail next save" option doesn't work as expected. The error
> snackbar appears without me tapping any notice, and if I had opened a notice earlier, it gets
> reverted to unread. Find the cause and fix it without adding unnecessary code.

**Outcome:** The mock adapter checked the failure flag after its delay, so an earlier in-flight save
consumed it. The flag is now read when the request starts, and saves use a shorter 0.5 s delay while
the list load keeps the 5 s delay.

## Prompt 3: Skeleton after tapping Retry

**Goal:** Show the loading skeleton after tapping Retry on the error screen.

**Prompt:**

> After testing "Fail next load", when I tap Retry the error screen stays until the list is loaded.
> I want the loading skeleton to show after tapping Retry as well.

**Outcome:** Added `skipLoadingOnRefresh: false` to the `when` call in `notices_screen.dart`, so a
retry shows the loading state.

## Prompt 4: Bonus features

**Goal:** Add the optional bonus features from the brief.

**Prompt:**

> Now add the bonus features: swipe to mark read or unread with undo, and an attachment chip when a
> notice has a link. Add the updated and necessary changes only.

**Outcome:** Added a mark-unread endpoint, repository method and per-notice local storage, a general
`setRead` in the controller, swipe with undo, and an attachment chip built from a `link` field.

## Prompt 5: Snackbar not disappearing

**Goal:** Make the "Marked as read/unread" snackbar disappear after a short time.

**Prompt:**

> The attachment chip shows and toggling read/unread works, but the "marked as read" and "marked as
> unread" messages stay after the task is done. They should show for only about 5 seconds or less.

**Outcome:** Newer Flutter keeps snackbars with an action open. Added `persist: false` and a
duration.

## Prompt 6: Hide app bar controls without data

**Goal:** Hide the unread badge and "Mark all read" when there are no notices or loading failed or
loading state.

**Prompt:**

> When there is no data or the load failed, the empty and error states show, but the app bar still
> shows the unread count and the "Mark all read" button. They should be hidden when there are no
> notices or the data could not be loaded.

**Outcome:** Added a `hasNotices` check in `notices_screen.dart`, and wrapped the badge and button
in it.

## Prompt 7: Showing the empty state in the demo

**Goal:** Find a way to display the empty state during the app demo.

**Prompt:**

> I want to show the empty state when there is no data without commenting out the mick data. I
> should be added as an option in the debug menu, next to the load and save fail options to test
> easily.

**Outcome:** Added "Show empty list" / "Show notices again" toggle in the debug menu, which reloads
the list.

## Prompt 8: Error state with real connectivity

**Goal:** Make the error state appear when the internet is turned off, as the requirement.

**Prompt:**

> The brief says turning off the internet should show the error state, and Retry should work after
> reconnecting. I turned wifi off, but the app still shows the list, and after pull to refresh also
> shows it.

**Outcome:** The mock never used the network. Added an online check (a DNS lookup) to the mock
adapter, so loads and saves fail when the device is offline.

## Prompt 9: Error state without pulling to refresh

**Goal:** Show the error state as soon as the internet goes off.

**Prompt:**

> Turning wifi off and then pulling to refresh works, but the requirement says turning wifi off
> should show the error state, without pulling refresh.

**Outcome:** Added `connectivity_plus` and an `isOnline` provider. The controller listens to it and
switches to the error state when the connection is lost.

> (Attached: Assessment_Brief.pdf)

<!-- Append any further prompts here, one by one, in order. -->
