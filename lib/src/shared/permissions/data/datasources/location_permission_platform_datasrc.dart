import 'package:geolocator/geolocator.dart';

import '../../domain/entities/permission_status_enum.dart';
import 'permission_platform_datasrc.dart';

// The location permission through geolocator; the manifest asks for the approximate (coarse) one only.
final class LocationPermissionPlatformDatasource implements PermissionPlatformDatasource {
  const LocationPermissionPlatformDatasource(this._geolocator);

  final GeolocatorPlatform _geolocator;

  static PermissionStatus _statusOf(LocationPermission permission) => switch (permission) {
    LocationPermission.whileInUse || LocationPermission.always => PermissionStatus.granted,
    LocationPermission.denied => PermissionStatus.denied,
    LocationPermission.deniedForever => PermissionStatus.blocked,
    LocationPermission.unableToDetermine => PermissionStatus.unavailable,
  };

  @override
  Future<PermissionStatus> check() async => _statusOf(await _geolocator.checkPermission());

  @override
  Future<PermissionStatus> request() async => _statusOf(await _geolocator.requestPermission());

  @override
  Future<void> openSettings() async => _geolocator.openAppSettings();
}
