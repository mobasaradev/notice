# Notice 101

A single-screen, bilingual (English / বাংলা) notice board for students, built with Flutter.
Unread notices stand out, tapping one opens its full text and marks it read at once, and a
failed save rolls back with a friendly Retry.

<p align="center">
  <img src="assets/gif/mockup.gif" alt="Notice 101 walkthrough" width="320">
</p>

> All data is fictional and comes from a local mock API. No real keys, no real server.

## Tech stack

| Area | Choice |
|---|---|
| Flutter / Dart | **Flutter 3.50.2** (stable), **Dart 3.14.2** (project constraint `sdk: ^3.11.5`) |
| State management | `flutter_riverpod` 3.5 + `riverpod_annotation` / `riverpod_generator` (code generation) |
| Models | `freezed` 4 for the entity and the screen state |
| Navigation | `go_router` 18 |
| Networking | `dio` with a custom `HttpClientAdapter` as the mock server |
| Local storage | `shared_preferences` (read flags only) |
| Localization | `easy_localization` (English and Bangla, no hard-coded text) |
| UI | `material_ui` (Flutter 3.50 moved the Material widgets out of the SDK), light and dark theme |
| Other | `intl` (dates), `url_launcher` (attachment links) |
| Tests | `flutter_test`: unit, widget and source-guard tests |

## How to run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generates freezed / riverpod code
flutter run
```

Checks:

```bash
flutter analyze        # clean
dart format .          # formatted
flutter test           # 37 tests
```

The first Android build downloads Gradle 9.5.0 and is slow. Later builds are fast.

## What it does (against the brief)

| Brief item | Status |
|---|---|
| List with unread notices standing out, read ones faded | Done. Unread: "New" label and bold title. Read: faded |
| All / Unread chips and an unread count badge | Done. The badge counts down the moment you tap |
| Pull to refresh | Done, with the skeleton shown |
| Optimistic mark as read on open, with rollback and Retry | Done |
| Mark all read, with rollback | Done |
| Guard against double taps | Done. A notice with a save in flight ignores further taps |
| Loading (5 s skeleton), empty, error + Retry, "all caught up" states | Done, all reachable from the Debug options |
| Repository pattern with a mock API and a 5 s delay | Done (Dio mock adapter) |
| Read state survives a restart | Done (`shared_preferences`) |
| English and Bangla, theme colours, light and dark mode | Done |
| Bonus: category chips, swipe to mark read/unread with Undo, attachment chip | Done |

**One deliberate difference from the brief:** the brief expands the card in place. Here a tap
opens the full text in a **bottom sheet** (with a close button and the attachment chip), and the
card stays compact. It still marks the notice read immediately, and the sheet only opens if the
save succeeds.

### Seeing every state

Open the **⋮ menu → Debug options**. These are the "small debug switch" from the brief.
There are no random errors, and each switch closes the sheet when toggled.

| To see | Do this |
|---|---|
| **Loading** | Start the app or tap Retry. The mock API answers after **5 seconds**. |
| **Empty** | Turn on **Return an empty list**. |
| **Error + Retry** | Turn on **Fail the next load**, or turn the internet off and open the app. Then tap **Retry**. The switch turns itself off after one failure. |
| **Save failed (rollback)** | Turn on **Fail the next save**, then tap an unread notice. It goes back to unread, the sheet stays closed, and a snackbar offers **RETRY**. |
| **All caught up** | Filter **Unread**, then **Mark all read**. |

Read state survives a restart. To reset it, clear the app's data.

## Architecture

The app follows clean architecture with three layers per feature, and the dependencies point
inward:

```
presentation  →  domain  ←  data
```

- **Domain** is plain Dart: the `Notice` entity, the `NoticeFilter` enum, a `Failure` type and
  the `NoticesRepository` interface. It knows nothing about Flutter or Dio.
- **Data** implements that interface. A Dio client talks to a mock server, DTOs turn JSON into
  entities, and a small local source stores the read flags.
- **Presentation** is the screen, its widgets and a Riverpod controller. It depends only on the
  repository interface and **never imports the data layer**. Only the composition root
  (`core/di`) knows which implementation is used, so tests swap in a fake repository.

### State and data flow

1. `NoticesController` (a Riverpod `AsyncNotifier`) loads the list and owns the filter and the
   set of notices that are being saved.
2. A tap flips the notice to read **immediately** (optimistic update) and sends the save.
3. If the save succeeds, nothing more happens. If it fails, the controller flips the notice
   back and returns `false`, and the screen shows a snackbar with **Retry**.
4. A pull to refresh never undoes a tap that is still saving.

State is immutable (`freezed`) and widgets rebuild only from controller state.

### Errors

The repository turns every error into a single `Failure`. The UI only ever sees a `Failure`,
so no raw error text can reach the screen.

### Mock API

A custom Dio `HttpClientAdapter` serves the endpoints from the brief:

| Call | Returns |
|---|---|
| `GET /notices` | `{ server_time, notices: [...] }` |
| `GET /notices?filter=unread` | the same shape, unread only |
| `POST /notices/{id}/read` | `{ id, is_read: true }` |
| `POST /notices/read-all` | `{ updated: <count> }` |
| `POST /notices/{id}/unread` | extra call, used by swipe and Undo |

Read flags are kept in memory inside the mock (the next `GET` reflects them) and the
repository also saves them to `shared_preferences`, so they survive a restart. The mock checks
real connectivity with a DNS lookup, so with the internet off, loads and saves fail like a real
server would.

### Quality checks

- `flutter analyze` and `dart format` are clean.
- Unit tests cover the repository and mock API, widget tests cover every state and the Bangla
  UI, and the controller tests cover the optimistic update, rollback, double taps and refresh.
- **Source-guard tests** (`test/guards`) fail if `lib/` gets comments, a method that returns a
  `Widget`, a `presentation` or `domain` import of `data`, or a `print` call.
- Resources are released: the skeleton's animation controller, the mock server and the Dio
  client are disposed, and the controller checks `ref.mounted` after every await.

## Key decisions

1. **5 second load delay.** The brief says 5 s in its states section but "about half a second"
   in the generic mock API paragraph. The checklist asks to verify a 5 s skeleton, so loads take
   5 s. **Saves take 600 ms** so the optimistic update and rollback are visible without a long
   wait. Both are constructor values of `MockNoticesAdapter`.
2. **Optimistic update, then rollback.** The notice flips immediately. If the save fails it
   flips back and a snackbar offers Retry.
3. **A refresh never undoes a pending tap.** Notices with a save in flight keep their local
   state when a refresh response arrives.
4. **Unread is not colour alone.** Unread cards have a bold title and a "New" label. Read cards
   fade. Cards also have screen-reader labels.
5. **Darker teal for text.** White on `#0891B2` is 3.7:1, below WCAG AA for small text. Text and
   filled chips use `#0E7490` (5.4:1). `#0891B2` stays as the brand accent.
6. **Local filtering.** Filters run on the loaded list for instant response. The mock still
   supports `GET /notices?filter=unread`, and it is tested.
7. **`published_at` is only a time of day in the brief**, but the UI shows "2 h ago" and
   "Yesterday". The mock JSON has a `days_ago` field that is combined with the server time
   (never in the future).
8. **Hand-written DTO parsing.** `json_serializable` was dropped because the DTOs are tiny.
   `freezed` and Riverpod code generation are used as the brief asks.
9. **Riverpod auto-retry is turned off** (`ProviderScope(retry: ...)`). Otherwise the error
   state would never appear and Retry would not be the user's choice.
10. **Snackbars close after 2 seconds** and can be swiped away.
11. **Native launch screen** shows the logo on its own dark background. There is no splash
    screen inside Flutter.

## What I cut / limits

- No reset button for read state (clear the app's data instead).
- No pagination, search or push notifications.
- The mock server checks the device's network, so an emulator with a working connection counts
  as online.
- No automated end-to-end test. The flows are covered by unit and widget tests and by running
  on a phone.

## What I would do with more time

- An integration test that drives the real app through all the states.
- Golden tests for light, dark and Bangla.
- A real offline cache of the last list.
- Undo for "Mark all read".
- Crash reporting, CI, and release setup (app icon, signing, flavors).
- Questions for the team: should the Unread filter hide a notice the moment it is read? Is
  `published_at` a full timestamp on the real API? Should failed saves retry in the background?
