# Local Waiting Room App

A Flutter application built through **Workshop 1** and **Workshop 2** of the
Flutter workshop series.

- **Workshop 1** (in the Git history): static waiting-room card with a live
  timestamp widget.
- **Workshop 2**: interactive local waiting room with state management and
  Test-Driven Development.

## Features

- Add a client to the queue from a text field.
- Remove a client with the delete button next to their name.
- Queue counter that updates dynamically with `setState()`.
- Business logic isolated in `WaitingRoomManager`, independent of the UI.
- Unit tests for the manager and widget tests for the UI interactions.

## Architecture

```
lib/
  waiting_room_manager.dart  # Queue logic (add/remove/list clients)
  main.dart                  # WaitingRoomApp + WaitingRoomScreen (StatefulWidget)
test/
  waiting_room_manager_test.dart  # Unit tests (TDD)
  waiting_room_widget_test.dart   # Widget tests (TDD)
.github/workflows/ci.yml          # flutter test + flutter analyze
```

## TDD cycle

1. **Red** — write the failing unit/widget test.
2. **Green** — write the minimal code needed to pass.
3. **Refactor** — improve the code with the tests as a safety net.

## Getting started

```bash
flutter pub get
flutter run
```

## Tests and analysis

```bash
flutter test
flutter analyze
```
