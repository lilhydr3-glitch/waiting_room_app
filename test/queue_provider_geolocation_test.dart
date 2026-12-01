import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:waiting_room_app/geolocation_service.dart';
import 'package:waiting_room_app/local_queue_service.dart';
import 'package:waiting_room_app/queue_provider.dart';

import 'queue_provider_geolocation_test.mocks.dart';

@GenerateMocks([GeolocationService])
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('addClient saves client with geolocation', () async {
    final mockGeo = MockGeolocationService();
    final mockPos = Position(
      latitude: 37.7749,
      longitude: -122.4194,
      timestamp: DateTime.now(),
      accuracy: 5.0,
      altitude: 10.0,
      altitudeAccuracy: 1.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
    );
    when(mockGeo.getCurrentPosition()).thenAnswer((_) async => mockPos);

    final provider = QueueProvider(
      localDb: LocalQueueService(inMemory: true),
      geoService: mockGeo,
    );

    await provider.addClient('Test User');

    final client = provider.clients.last;
    expect(client['name'], 'Test User');
    expect(client['lat'], 37.7749);
    expect(client['lng'], -122.4194);
  });

  test('addClient stores null location when it is unavailable', () async {
    final mockGeo = MockGeolocationService();
    when(mockGeo.getCurrentPosition()).thenAnswer((_) async => null);

    final provider = QueueProvider(
      localDb: LocalQueueService(inMemory: true),
      geoService: mockGeo,
    );

    await provider.addClient('No GPS');

    final client = provider.clients.last;
    expect(client['lat'], isNull);
    expect(client['lng'], isNull);
  });
}
