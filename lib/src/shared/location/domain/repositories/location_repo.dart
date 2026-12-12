import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/location_entity.dart';

abstract class LocationRepository {
  // The city the user picked; with none, the phone's position, failing with a GDLocation…Exception the panel can act on.
  Future<Either<GDException, LocationEntity>> getLocation();

  Future<Either<GDException, void>> saveCity(CityLocationEntity city);

  // Forgets the picked city, so the phone's position is used again.
  Future<Either<GDException, void>> useDeviceLocation();

  // The picked city now, then again on every change; null while the phone's position is used.
  Stream<Either<GDException, CityLocationEntity?>> watchCity();
}
