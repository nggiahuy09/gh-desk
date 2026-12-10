import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/clock_precision_enum.dart';

abstract class ClockRepository {
  // The local time cut down to the precision, now and again at every new minute or second.
  Stream<Either<GDException, DateTime>> watchNow(ClockPrecision precision);
}
