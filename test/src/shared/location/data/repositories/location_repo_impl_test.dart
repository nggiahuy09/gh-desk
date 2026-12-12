import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/shared/location/data/datasources/local/location_local_datasrc.dart';
import 'package:gh_deck/src/shared/location/data/datasources/location_platform_datasrc.dart';
import 'package:gh_deck/src/shared/location/data/repositories/location_repo_impl.dart';
import 'package:gh_deck/src/shared/location/domain/entities/location_entity.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/fake_geolocator.dart';
import '../../../../../helpers/log_capture.dart';

const _cityKey = 'location.city';
const _daNang = CityLocationEntity(latitude: 16.0678, longitude: 108.2208, name: 'Đà Nẵng');

// The repository resolves its datasources at construction, so each test registers its geolocator first.
LocationRepositoryImpl _repositoryWith(FakeGeolocator geolocator) {
  getIt.registerSingleton(LocationPlatformDatasource(geolocator));
  return LocationRepositoryImpl();
}

void main() {
  late GDDatabase database;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    getIt.registerSingleton(LocationLocalDatasource(database.settingsDao));
    addTearDown(() async {
      await getIt.reset();
      await database.close();
    });
  });

  group('device location', () {
    test('with no city picked it asks for a low-power fix and rounds it to two decimals', () async {
      final geolocator = FakeGeolocator(currentPosition: positionAt(21.028511, 105.854167));

      final location = await _repositoryWith(geolocator).getLocation();

      expect(location.toNullable(), const DeviceLocationEntity(latitude: 21.03, longitude: 105.85));
      final settings = geolocator.locationSettings.single;
      expect(settings?.accuracy, LocationAccuracy.low);
      expect(settings?.timeLimit, const Duration(seconds: 15));
      // Play services location can give nothing on some ROMs; Android's own providers always answer.
      expect(settings, isA<AndroidSettings>().having((settings) => settings.forceLocationManager, 'forceLocationManager', isTrue));
    });

    test('rounding works south of the equator and west of Greenwich', () async {
      final geolocator = FakeGeolocator(currentPosition: positionAt(-33.868820, -151.209295));

      expect((await _repositoryWith(geolocator).getLocation()).toNullable(), const DeviceLocationEntity(latitude: -33.87, longitude: -151.21));
    });

    test('with no fix in time it falls back to the last known one', () async {
      final geolocator = FakeGeolocator(currentPositionError: TimeoutException('no fix'), lastKnownPosition: positionAt(10.776889, 106.700806));

      expect((await _repositoryWith(geolocator).getLocation()).toNullable(), const DeviceLocationEntity(latitude: 10.78, longitude: 106.70));
      expect(geolocator.calls, ['getCurrentPosition', 'getLastKnownPosition']);
      expect(geolocator.lastKnownForcedLocationManager, [true]);
    });

    test('a failed position update also falls back to the last known fix', () async {
      final geolocator = FakeGeolocator(currentPositionError: const PositionUpdateException('no provider'), lastKnownPosition: positionAt(21.03, 105.85));

      expect((await _repositoryWith(geolocator).getLocation()).toNullable(), const DeviceLocationEntity(latitude: 21.03, longitude: 105.85));
    });

    test('with no fix and no last known one it fails as unavailable', () async {
      final geolocator = FakeGeolocator(currentPositionError: TimeoutException('no fix'));

      expect((await _repositoryWith(geolocator).getLocation()).getLeft().toNullable(), isA<GDLocationUnavailableException>());
    });

    test('without the permission it fails as such, with no fallback', () async {
      final geolocator = FakeGeolocator(currentPositionError: const PermissionDeniedException('denied'), lastKnownPosition: positionAt(21.03, 105.85));

      expect((await _repositoryWith(geolocator).getLocation()).getLeft().toNullable(), isA<GDLocationPermissionException>());
      expect(geolocator.calls, ['getCurrentPosition']);
    });

    test('with location switched off it fails as such, with no fallback', () async {
      final geolocator = FakeGeolocator(currentPositionError: const LocationServiceDisabledException(), lastKnownPosition: positionAt(21.03, 105.85));

      expect((await _repositoryWith(geolocator).getLocation()).getLeft().toNullable(), isA<GDLocationServiceException>());
      expect(geolocator.calls, ['getCurrentPosition']);
    });

    test('any other platform error is an unknown failure', () async {
      final geolocator = FakeGeolocator(currentPositionError: PlatformException(code: 'channel-error'));

      expect((await _repositoryWith(geolocator).getLocation()).getLeft().toNullable(), isA<GDUnknownException>());
    });
  });

  group('picked city', () {
    test('a saved city is used as it is, without asking the phone for its position', () async {
      final geolocator = FakeGeolocator(currentPosition: positionAt(21.03, 105.85));
      final repository = _repositoryWith(geolocator);

      expect((await repository.saveCity(_daNang)).isRight(), isTrue);

      expect((await repository.getLocation()).toNullable(), _daNang);
      expect(geolocator.calls, isEmpty);
      expect(await database.settingsDao.read(_cityKey, (json) => json), {'name': 'Đà Nẵng', 'latitude': 16.0678, 'longitude': 108.2208});
    });

    test('going back to the device location forgets the city', () async {
      final repository = _repositoryWith(FakeGeolocator(currentPosition: positionAt(21.03, 105.85)));
      await repository.saveCity(_daNang);

      expect((await repository.useDeviceLocation()).isRight(), isTrue);

      expect(await database.settingsDao.read(_cityKey, (json) => json), isNull);
      expect((await repository.getLocation()).toNullable(), const DeviceLocationEntity(latitude: 21.03, longitude: 105.85));
    });

    test('a stored city of another shape is ignored with a warning, and the device location is used', () async {
      final records = captureLogs();
      await database.settingsDao.write(_cityKey, {'name': 'Đà Nẵng', 'latitude': '16.0678'});

      final location = await _repositoryWith(FakeGeolocator(currentPosition: positionAt(21.03, 105.85))).getLocation();

      expect(location.toNullable(), const DeviceLocationEntity(latitude: 21.03, longitude: 105.85));
      expect(
        records.where((record) => record.loggerName == 'Location').map((record) => (record.level, record.message)),
        [(Level.WARNING, 'Ignored unreadable value under location.city (CheckedFromJsonException)')],
      );
    });
  });

  group('watchCity', () {
    test('sends no city at first, then each picked city, then none again after going back to the phone', () async {
      final repository = _repositoryWith(FakeGeolocator());
      final emitted = expectLater(repository.watchCity().map((result) => result.toNullable()), emitsInOrder([null, _daNang, null]));
      await pumpEventQueue();

      await repository.saveCity(_daNang);
      await pumpEventQueue();
      await repository.useDeviceLocation();

      await emitted;
    });

    test('a stored city that is not a JSON object reads as none, with a warning', () async {
      final records = captureLogs();
      await database.settingsDao.write(_cityKey, 'Đà Nẵng');

      expect((await _repositoryWith(FakeGeolocator()).watchCity().first).toNullable(), isNull);
      expect(records.map((record) => record.message), contains('Ignored unreadable value under location.city (String)'));
    });
  });
}
