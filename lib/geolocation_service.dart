import 'package:geolocator/geolocator.dart';

/// Wraps the device geolocation plugin so it can be mocked in tests.
class GeolocationService {
  /// Returns the current position, or null when permission is denied,
  /// location services are disabled, or the request times out.
  Future<Position?> getCurrentPosition() async {
    // 1. Check and request permission.
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      return null;
    }

    // 2. Ensure location services are enabled.
    if (!await Geolocator.isLocationServiceEnabled()) {
      return null;
    }

    // 3. Fetch the position.
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (e) {
      // Permission can be revoked or the GPS can time out; never crash the app.
      return null;
    }
  }
}
