import 'package:fpdart/fpdart.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repo.dart';
import '../datasources/local/location_local_datasrc.dart';
import '../datasources/local/models/city_model.dart';
import '../datasources/location_platform_datasrc.dart';

final class LocationRepositoryImpl extends LocationRepository with GDRepository {
  final LocationLocalDatasource _local = getIt.get<LocationLocalDatasource>();
  final LocationPlatformDatasource _platform = getIt.get<LocationPlatformDatasource>();

  // Two decimals is about 1 km; the weather cache counts fixes a few steps apart as the same place.
  static CityLocationEntity _cityEntityOf(CityModel city) => CityLocationEntity(latitude: city.latitude, longitude: city.longitude, name: city.name);

  static double _rounded(double degrees) => (degrees * 100.0).roundToDouble() / 100.0;

  // A low-power fix usually comes in seconds; past this the last known fix is used.
  static const _fixTimeLimit = Duration(seconds: 15);

  @override
  Future<Either<GDException, LocationEntity>> getLocation() => guard(() async {
    final city = await _local.readCity();
    if (city != null) return _cityEntityOf(city);

    final position = await _currentOrLastKnownPosition();
    return DeviceLocationEntity(latitude: _rounded(position.latitude), longitude: _rounded(position.longitude));
  });

  @override
  Future<Either<GDException, void>> saveCity(CityLocationEntity city) =>
      guard(() => _local.writeCity(CityModel(name: city.name, latitude: city.latitude, longitude: city.longitude)));

  @override
  Future<Either<GDException, void>> useDeviceLocation() => guard(_local.removeCity);

  @override
  Stream<Either<GDException, CityLocationEntity?>> watchCity() => guardStream(_local.watchCity().map((city) => city == null ? null : _cityEntityOf(city)));

  // A desk display rarely moves, so with no fix in time the last known one is still the right place.
  Future<Position> _currentOrLastKnownPosition() async {
    try {
      return await _platform.getCurrentPosition(_fixTimeLimit);
    } on GDLocationUnavailableException {
      final lastKnown = await _platform.getLastKnownPosition();
      if (lastKnown == null) rethrow;
      return lastKnown;
    }
  }
}
