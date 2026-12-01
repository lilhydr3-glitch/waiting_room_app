# Waiting Room App

A small Flutter application built for **Workshop 1**. It displays a waiting-room
card that greets a patient and shows a live clock updated every second.

## Features

- `WaitingRoomCard` — stateless card showing a greeting and the timestamp widget.
- `WaitingRoomTimestamp` — stateful widget with a `Timer.periodic` that refreshes
  the current date/time every second and cancels the timer in `dispose()`.
- Widget test covering the card content.
- GitHub Actions CI running `flutter test` and `flutter analyze` on pushes and
  pull requests to `main`.

## Getting started

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
flutter analyze
```

## Project structure

```
lib/
  main.dart                   # App entry point and home screen
  waiting_room_card.dart      # Greeting card widget
  waiting_room_timestamp.dart # Live timestamp widget
test/
  waiting_room_card_test.dart # Widget test
.github/workflows/ci.yml      # CI pipeline
```

## Workshop workflow

1. Initial project setup committed on `main`.
2. Feature work done on `feature/waiting-card-refactor`.
3. Pull request opened and merged into `main`.
4. CI runs tests and static analysis on the pull request and on `main`.
