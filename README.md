# Notice 101

A small, bilingual (English / বাংলা) notice board for students, built with Flutter.
Unread notices stand out, tapping a notice opens it in a bottom sheet and marks it read straight
away, and a failed save rolls back kindly.

> All data is fictional and comes from a local mock API. No real keys, no real server.

## How to run

```bash
flutter pub get
dart run build_runner build      # generates freezed / riverpod code
flutter run
```

Checks:

```bash
flutter analyze        # clean
dart format .          # formatted
flutter test           # 32 tests (unit, widget and source guards)
```

Needs Flutter 3.41 / Dart 3.11 (the version this was built with).

### Seeing every state (the brief's checklist)

Open the **⋮ menu → Debug options**. These are the "small debug switch" from the brief.
There are no random errors.

| To see | Do this |
|---|---|
| **Loading** | Just start the app or tap Retry. The mock API answers after **5 seconds**, so the skeleton stays visible for the full 5 s. |
| **Empty** | Turn on **Return an empty list**, then pull to refresh (or restart). |
| **Error + Retry** | **Turn the internet off** (airplane mode) and open the app or tap Retry: the error view shows. Turn it back on and tap Retry: it loads. Or turn on **Fail the next load** (you can flip it while the skeleton is showing). The error view appears; tap **Retry** and it loads. The switch turns itself off after one failure. |
| **Save failed (rollback)** | Turn on **Fail the next save**, then open an unread notice. It goes unread again and a snackbar offers **RETRY**. |
| **All caught up** | Filter **Unread**, then **Mark all read** (or read them all). |

Read state survives a restart: read a few notices, kill the app, reopen it.
To reset, clear the app's data.

## What it does

- Notices list with **All / Unread** chips, plus **Exams / Classes / General** chips (bonus).
- Unread count badge next to the title; it counts down the moment you tap.
- **Bottom sheet**: tapping a card opens the full text (and the attachment) in a sheet, and marks it read. No separate detail screen.
- **Optimistic mark-as-read** and **Mark all read**, both rolled back if the save fails.
  Double taps are ignored while a save is in flight.
- **Swipe** a card either way to mark read/unread, with **Undo** (bonus).
- **Attachment chip** when a notice has a link (bonus).
- Pull to refresh; skeleton, empty, error and "You're all caught up" views.
- English and Bangla (switch in the ⋮ menu), light and dark mode (follows the system).

## Architecture

```
lib/
  core/
    di/            providers and wiring (composition root)
    router/        go_router setup
    theme/         palette, spacing constants, light and dark themes
    network/       device connectivity check
    helper/        time and count formatting
  features/notices/
    domain/        Notice (freezed), NoticeFilter, Failure, NoticesRepository (interface)
    data/          mock Dio adapter, API, DTOs, local read-state storage, repository implementation
    presentation/
      controller/  NoticesController, NoticesState
      helper/      snackbars with retry/undo, link opening, enum extensions
      widgets/     notice card, notice sheet, content, chips, skeleton, swipe, debug sheet
      notices_screen.dart
assets/mock/       notices.json (12 notices)      assets/translations/  en.json, bn.json
test/              data, controller and widget tests, plus guards/ (source rules)
```

- **Layers:** `domain` has no Flutter or Dio. `presentation` never imports `data`.
  Only `core/di/app_providers.dart` (the composition root) wires the repository
  implementation to the `NoticesRepository` interface.
- **State:** `flutter_riverpod` + `riverpod_annotation`. One `AsyncNotifier`
  (`NoticesController`) owns the list, filter and in-flight saves. Its save
  methods return `true`/`false`, and the screen shows the snackbar (with Retry or Undo)
  when a save fails. `freezed` for immutable state and the entity.
- **Source guards:** `test/guards` fails the build if `lib/` gets comments, a method that
  returns a `Widget`, a `presentation` or `domain` import of `data`, or a `print` call.
- **Resources:** the skeleton's animation controller, the debug flags and the Dio client
  are all disposed; the controller checks `ref.mounted` after every await.
- **Errors:** the repository turns every error into a `Failure`. The UI
  only ever sees a `Failure`, so no raw error text can reach the screen.
- **Mock API:** a custom Dio `HttpClientAdapter` that serves the four endpoints from the
  brief (plus `POST /notices/{id}/unread` for swipe-undo). Read flags are kept in memory
  in the adapter, and the repository also saves them in `shared_preferences`, so read
  state survives a restart. Nothing else is stored locally.

## Key decisions

1. **5 second load delay.** The brief says 5 s in the "States" and "Must have" sections,
   but "about half a second" in the generic Mock API paragraph. The checklist explicitly
   asks to verify the skeleton for 5 s, so loads take 5 s. **Saves take 600 ms**, so the
   optimistic update and the rollback are visible without a 5 s wait. Both are in
   the `MockNoticesAdapter` constructor.
2. **Optimistic update, then rollback.** The notice flips immediately; if the save fails
   it flips back and a snackbar offers Retry.
3. **A refresh never undoes a pending tap.** Notices with a save in flight keep their
   local state when a refresh response arrives.
4. **Unread is not colour alone.** Unread cards have a "New" label with a dot, a bold
   title and a stronger border. Read cards fade. Cards also have screen-reader labels.
5. **Darker teal for text.** White on `#0891B2` is 3.7:1, below WCAG AA for small text.
   Text and filled chips use `#0E7490` (5.4:1); `#0891B2` stays for the brand accent.
6. **Local filtering.** Filters run on the loaded list for instant response. The mock still
   supports `GET /notices?filter=unread` and it is tested.
7. **`published_at` is only a time of day in the brief**, but the UI shows "2 h ago" and
   "Yesterday". I added a `days_ago` field to the mock JSON and combine it with the server
   time (never in the future).
8. **No `json_serializable`.** Its newest versions need a newer Dart than this project
   (3.11), and the DTOs are tiny, so `fromJson` is hand-written. `freezed` and Riverpod
   codegen are used as asked.
9. **Riverpod auto-retry is turned off** (`ProviderScope(retry: ...)`), otherwise the
    error state would never appear and Retry would not be the user's choice.

## What I cut / limits

- **The mock "server" checks real connectivity** (a DNS lookup, in parallel with the 5 s wait). With the internet off, loads and saves fail like a real server would, so the error state, Retry and the rollback all appear. Because it checks the device's network, an emulator with a working connection counts as online.
- No reset button for read state (clear app data instead).
- No pagination, search or push notifications.
- Not yet run on a physical device or emulator in this environment: it is covered by
  unit and widget tests, `flutter analyze` and `dart format`. Screenshots and the screen
  recording still need to be captured on a phone.

## What I would do with more time

- Integration test that drives the real app through all five states.
- Golden tests for light/dark and Bangla.
- Real connectivity detection and an offline cache of the last list.
- Undo for "Mark all read".
- Analytics hooks, and release setup (app icon, splash, signing, flavors).
- Questions I would ask the team: should the Unread filter hide a notice the moment it is
  read? Is `published_at` a full timestamp on the real API? Should failed saves retry in
  the background?
