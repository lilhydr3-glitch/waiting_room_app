import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:waiting_room_app/local_queue_service.dart';

void main() {
  setUpAll(() {
    // Use the in-memory FFI database for tests.
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('insertClientLocally adds a record to the database', () async {
    final service = LocalQueueService(inMemory: true);
    await service.insertClientLocally({
      'id': 'test-123',
      'name': 'Alice',
      'lat': 40.71,
      'lng': -74.00,
      'created_at': '2024-01-01T00:00:00Z',
      'is_synced': 0,
    });

    final clients = await service.getUnsyncedClients();
    expect(clients.length, 1);
    expect(clients[0]['name'], 'Alice');
  });

  test(
    'markClientAsSynced removes the client from the unsynced list',
    () async {
      final service = LocalQueueService(inMemory: true);
      await service.insertClientLocally({
        'id': 'test-456',
        'name': 'Bob',
        'lat': null,
        'lng': null,
        'created_at': '2024-01-02T00:00:00Z',
        'is_synced': 0,
      });

      await service.markClientAsSynced('test-456');

      expect(await service.getUnsyncedClients(), isEmpty);
      final all = await service.getClients();
      expect(all.single['is_synced'], 1);
    },
  );

  test('getClients returns records ordered by creation date', () async {
    final service = LocalQueueService(inMemory: true);
    await service.insertClientLocally({
      'id': 'second',
      'name': 'Second',
      'lat': null,
      'lng': null,
      'created_at': '2024-01-02T00:00:00Z',
      'is_synced': 0,
    });
    await service.insertClientLocally({
      'id': 'first',
      'name': 'First',
      'lat': null,
      'lng': null,
      'created_at': '2024-01-01T00:00:00Z',
      'is_synced': 0,
    });

    final clients = await service.getClients();
    expect(clients.map((c) => c['name']), ['First', 'Second']);
  });
}
