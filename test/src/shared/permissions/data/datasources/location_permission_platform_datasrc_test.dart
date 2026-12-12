import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:gh_deck/src/shared/permissions/data/datasources/location_permission_platform_datasrc.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';

import '../../../../../helpers/fake_geolocator.dart';

// What the permission gate reads for each answer geolocator can give.
const Map<LocationPermission, PermissionStatus> _statusByPermission = {
  LocationPermission.whileInUse: PermissionStatus.granted,
  LocationPermission.always: PermissionStatus.granted,
  LocationPermission.denied: PermissionStatus.denied,
  LocationPermission.deniedForever: PermissionStatus.blocked,
  LocationPermission.unableToDetermine: PermissionStatus.unavailable,
};

void main() {
  test('every geolocator permission maps to a gate status when checked', () async {
    for (final MapEntry(key: permission, value: status) in _statusByPermission.entries) {
      final geolocator = FakeGeolocator(permission: permission);

      expect(await LocationPermissionPlatformDatasource(geolocator).check(), status, reason: '$permission');
      expect(geolocator.calls, ['checkPermission']);
    }
  });

  test('a request returns the status after the pop-up closes', () async {
    final granted = FakeGeolocator(permission: LocationPermission.denied, permissionAfterRequest: LocationPermission.whileInUse);
    final refused = FakeGeolocator(permission: LocationPermission.denied, permissionAfterRequest: LocationPermission.deniedForever);

    expect(await LocationPermissionPlatformDatasource(granted).request(), PermissionStatus.granted);
    expect(await LocationPermissionPlatformDatasource(refused).request(), PermissionStatus.blocked);
    expect(granted.calls, ['requestPermission']);
  });

  test('opening settings opens the app settings screen', () async {
    final geolocator = FakeGeolocator();

    await LocationPermissionPlatformDatasource(geolocator).openSettings();

    expect(geolocator.calls, ['openAppSettings']);
  });
}
