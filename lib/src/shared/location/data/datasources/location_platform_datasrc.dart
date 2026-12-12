import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';

// The phone's position through geolocator; its failures leave as GDLocation…Exception, anything unexpected as it came.
final class LocationPlatformDatasource {
  const LocationPlatformDatasource(this._geolocator);

  final GeolocatorPlatform _geolocator;

  // Low power is enough for a city-level fix and works with the approximate (coarse) permission.
  Future<Position> getCurrentPosition(Duration timeLimit) => _mapFailures(
    () => _geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: LocationAccuracy.low, timeLimit: timeLimit),
    ),
  );

  // The last fix any app on the phone got; null when there is none.
  Future<Position?> getLastKnownPosition() => _mapFailures(_geolocator.getLastKnownPosition);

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
