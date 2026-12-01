import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:waiting_room_app/geolocation_service.dart';
import 'package:waiting_room_app/local_queue_service.dart';

/// Holds the waiting room queue and keeps the local SQLite database in sync
/// with Supabase.
///
/// Reads always come from the local database first, so the UI works offline.
/// Writes are stored locally and uploaded in the background when a Supabase
/// client is available.
class QueueProvider extends ChangeNotifier {
  QueueProvider({
    LocalQueueService? localDb,
    SupabaseClient? supabaseClient,
    GeolocationService? geoService,
  }) : _localDb = localDb ?? LocalQueueService(),
       _supabase = supabaseClient,
       _geoService = geoService ?? GeolocationService();

  final LocalQueueService _localDb;
  final SupabaseClient? _supabase;
  final GeolocationService _geoService;

  List<Map<String, dynamic>> _clients = [];
  bool _initialized = false;

  List<Map<String, dynamic>> get clients => List.unmodifiable(_clients);

  /// Returns the injected Supabase client, or the globally configured one.
  ///
  /// Returns null when Supabase was not initialized (for example in tests or
  /// when the app runs without a backend), in which case the app stays fully
  /// functional offline.
  SupabaseClient? get _client {
    if (_supabase != null) return _supabase;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    await _loadQueue();
  }

  Future<void> _loadQueue() async {
    // 1. Load from the local DB immediately (offline support).
    _clients = await _localDb.getClients();
    notifyListeners();

    // 2. Sync unsynced records to Supabase.
    await _syncLocalToRemote();

    // 3. Subscribe to real-time updates.
    _setupRealtimeSubscription();
  }

  Future<void> _syncLocalToRemote() async {
    final client = _client;
    if (client == null) return;

    final unsynced = await _localDb.getUnsyncedClients();
    var syncedAny = false;

    for (final localClient in unsynced) {
      try {
        final remoteClient = Map<String, dynamic>.from(localClient)
          ..remove('is_synced');

        await client.from('clients').upsert(remoteClient);
        await _localDb.markClientAsSynced(localClient['id'] as String);
        syncedAny = true;
      } catch (e) {
        // Log the error but continue syncing the other records.
        debugPrint('Sync failed for ${localClient['id']}: $e');
      }
    }

    if (syncedAny) {
      _clients = await _localDb.getClients();
      notifyListeners();
    }
  }

  Future<void> addClient(String name) async {
    final position = await _geoService.getCurrentPosition();

    final newClient = {
      'id': const Uuid().v4(),
      'name': name,
      // Store null when the position is unavailable instead of a fake 0, 0.
      'lat': position?.latitude,
      'lng': position?.longitude,
      'created_at': DateTime.now().toIso8601String(),
      'is_synced': 0,
    };

    // Save locally immediately.
    await _localDb.insertClientLocally(newClient);

    // Update the UI instantly.
    _clients.add(newClient);
    _clients.sort(
      (a, b) =>
          (a['created_at'] as String).compareTo(b['created_at'] as String),
    );
    notifyListeners();

    // Attempt the sync without blocking the UI.
    unawaited(_syncLocalToRemote());
  }

  Future<void> removeClient(String id) async {
    await _localDb.deleteClientLocally(id);
    _clients.removeWhere((client) => client['id'] == id);
    notifyListeners();

    final client = _client;
    if (client != null) {
      try {
        await client.from('clients').delete().eq('id', id);
      } catch (e) {
        debugPrint('Remote delete failed for $id: $e');
      }
    }
  }

  Future<void> _refreshFromRemote() async {
    final client = _client;
    if (client == null) return;

    try {
      final rows = await client.from('clients').select();
      for (final row in rows) {
        final localRow = Map<String, dynamic>.from(row as Map);
        localRow['is_synced'] = 1;
        await _localDb.insertClientLocally(localRow);
      }
      _clients = await _localDb.getClients();
      notifyListeners();
    } catch (e) {
      debugPrint('Realtime refresh failed: $e');
    }
  }

  void _setupRealtimeSubscription() {
    final client = _client;
    if (client == null) return;

    client
        .channel('public:clients')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'clients',
          callback: (_) => unawaited(_refreshFromRemote()),
        )
        .subscribe();
  }

  @override
  void dispose() {
    unawaited(_localDb.close());
    super.dispose();
  }
}
