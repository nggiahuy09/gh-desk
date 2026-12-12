import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';

// The phone's position through geolocator; its failures leave as GDLocation…Exception, anything unexpected as it came.
final class LocationPlatformDatasource {
  const LocationPlatformDatasource(this._geolocator);

  final GeolocatorPlatform _geolocator;

  // Low power is enough for a city-level fix and works with the approximate (coarse) permission.
  // Android's own LocationManager, not Google Play services: on phones whose Play services location gives nothing
  // (Chinese ROMs such as ColorOS China) the fused request only times out, while the phone's network provider answers.
  // The other platforms ignore the Android-only fields.
  Future<Position> getCurrentPosition(Duration timeLimit) => _mapFailures(
    () => _geolocator.getCurrentPosition(
      locationSettings: AndroidSettings(accuracy: LocationAccuracy.low, timeLimit: timeLimit, forceLocationManager: true),
    ),
  );

  // The best last fix any provider on the phone holds; null when there is none.
  Future<Position?> getLastKnownPosition() => _mapFailures(() => _geolocator.getLastKnownPosition(forceLocationManager: true));

  Future<T> _mapFailures<T>(Future<T> Function() call) async {
    try {
      return await call.call();
    } on PermissionDeniedException catch (error, stackTrace) {
      throw GDLocationPermissionException(error, stackTrace);
    } on LocationServiceDisabledException catch (error, stackTrace) {
      throw GDLocationServiceException(error, stackTrace);
    } on TimeoutException catch (error, stackTrace) {
      throw GDLocationUnavailableException(error, stackTrace);
    } on PositionUpdateException catch (error, stackTrace) {
      throw GDLocationUnavailableException(error, stackTrace);
    }
  }
}
