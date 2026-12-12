import 'package:geolocator/geolocator.dart';

// Stands in for geolocator's platform side: canned permissions and positions, or a thrown error, and the calls it saw.
final class FakeGeolocator extends GeolocatorPlatform {
  FakeGeolocator({
    this.currentPosition,
    this.currentPositionError,
    this.lastKnownPosition,
    this.permission = LocationPermission.whileInUse,
    LocationPermission? permissionAfterRequest,
  }) : _permissionAfterRequest = permissionAfterRequest ?? permission;

  final Position? currentPosition;
  final Exception? currentPositionError;
  final Position? lastKnownPosition;
  final LocationPermission permission;
  final LocationPermission _permissionAfterRequest;

  final _calls = <String>[];
  final _lastKnownForcedLocationManager = <bool>[];
  final _locationSettings = <LocationSettings?>[];

  List<String> get calls => List.unmodifiable(_calls);

  // forceLocationManager of each getLastKnownPosition call.
  List<bool> get lastKnownForcedLocationManager => List.unmodifiable(_lastKnownForcedLocationManager);

  // The settings of each getCurrentPosition call.
  List<LocationSettings?> get locationSettings => List.unmodifiable(_locationSettings);

  @override
  Future<LocationPermission> checkPermission() async {
    _calls.add('checkPermission');
    return permission;
  }

  @override
  Future<LocationPermission> requestPermission() async {
    _calls.add('requestPermission');
    return _permissionAfterRequest;
  }

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) async {
    _calls.add('getCurrentPosition');
    _locationSettings.add(locationSettings);
    final error = currentPositionError;
    if (error != null) throw error;
    return currentPosition!;
  }

  @override
  Future<Position?> getLastKnownPosition({bool forceLocationManager = false}) async {
    _calls.add('getLastKnownPosition');
    _lastKnownForcedLocationManager.add(forceLocationManager);
    return lastKnownPosition;
  }

  @override
  Future<bool> openAppSettings() async {
    _calls.add('openAppSettings');
    return true;
  }
}

Position positionAt(double latitude, double longitude) => Position(
  latitude: latitude,
  longitude: longitude,
  timestamp: DateTime.utc(2026, 12, 12, 2),
  accuracy: 2000.0,
  altitude: 0.0,
  altitudeAccuracy: 0.0,
  heading: 0.0,
  headingAccuracy: 0.0,
  speed: 0.0,
  speedAccuracy: 0.0,
);
