import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/network_speed_entity.dart';

abstract class NetworkRepository {
  // The mobile data Android counted from the start up to the end. It keeps hourly totals, so pass the end of the day or month, not now.
  // GDUsageAccessException while usage access is not granted; always a Left before Android 9.
  Future<Either<GDException, int>> readMobileBytes({required DateTime from, required DateTime to});

  // Measured every 2 s while the app shows, the first value after 2 s; sent only when it changed.
  // A failed read arrives as a Left and measuring goes on.
  Stream<Either<GDException, NetworkSpeedEntity>> watchSpeed();
}
