# Local Waiting Room App

A Flutter waiting-room queue built across the workshop series. It is now
**offline-first**: clients are stored in a local SQLite database and synced to
Supabase when a backend is configured.

## Features

- Add and remove clients; the queue updates instantly.
- Local persistence with SQLite (`sqflite`), so the app works without internet.
- Background sync of unsynced clients to Supabase (`is_synced` flag).
- Optional real-time refresh from the `clients` table.
- Business logic in `QueueProvider` (`ChangeNotifier` + `provider`).
- Unit tests driven by TDD, including an in-memory SQLite test setup.

## Architecture

```
lib/
  local_queue_service.dart  # SQLite persistence (local_clients table)
  queue_provider.dart       # Queue state, offline-first sync
  main.dart                 # Provider setup + UI
test/
  local_queue_service_test.dart  # In-memory SQLite unit tests
.github/workflows/ci.yml          # flutter test + flutter analyze
```

## Running

```bash
flutter pub get
flutter run
```

The app runs fully offline by default. To enable Supabase sync, provide the
credentials at build time (never commit them):

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Expected `clients` table columns: `id`, `name`, `lat`, `lng`, `created_at`.

## Tests and analysis

```bash
flutter test
flutter analyze
```
