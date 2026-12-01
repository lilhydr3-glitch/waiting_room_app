# Local Waiting Room App

A Flutter waiting-room queue built across the workshop series. It is
**offline-first**: clients are stored in a local SQLite database, tagged with
their geolocation, and synced to Supabase when a backend is configured.

## Features

- Add and remove clients; the queue updates instantly.
- Local persistence with SQLite (`sqflite`), so the app works without internet.
- Background sync of unsynced clients to Supabase (`is_synced` flag).
- Optional real-time refresh from the `clients` table.
- Capture the client's location with `geolocator` and display it to 4 decimals
  (or "Location not captured" when permission is denied).
- Business logic in `QueueProvider` (`ChangeNotifier` + `provider`).
- TDD with unit and widget tests, including mocked geolocation.

## Architecture

```
lib/
  local_queue_service.dart  # SQLite persistence (local_clients table)
  geolocation_service.dart  # Permission handling + current position
  queue_provider.dart       # Queue state, offline-first sync, geolocation
  main.dart                 # Provider setup + UI
test/
  local_queue_service_test.dart        # In-memory SQLite unit tests
  queue_provider_geolocation_test.dart # Mocked geolocation unit tests
  waiting_room_widget_test.dart        # Widget tests for location display
.github/workflows/ci.yml                # flutter test + flutter analyze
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

### Location permissions

- **Android:** `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` are declared
  in `android/app/src/main/AndroidManifest.xml`. Restart the app after changing
  permissions (hot reload does not apply them).
- **iOS:** `NSLocationWhenInUseUsageDescription` is set in
  `ios/Runner/Info.plist`.

## Tests and analysis

```bash
flutter test
flutter analyze
```
