import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/clock_precision_enum.dart';
import '../../domain/repositories/clock_repo.dart';
import '../datasources/clock_ticker_datasrc.dart';

final class ClockRepositoryImpl extends ClockRepository with GDRepository {
  final ClockTickerDatasource _ticker = getIt.get<ClockTickerDatasource>();

  @override
  Stream<Either<GDException, DateTime>> watchNow(ClockPrecision precision) => guardStream(_ticker.watch(precision.interval));
}
