import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/battery_entity.dart';

abstract class BatteryRepository {
  // Read at once and whenever the app shows again, then every 5 s while charging and every 15 s otherwise, only while the app shows.
  // Every watcher shares one read: a later one gets the latest value at once.
  // Sends a value only when it changed; a failed read arrives as a Left and reading goes on.
  Stream<Either<GDException, BatteryEntity>> watchBattery();
}
