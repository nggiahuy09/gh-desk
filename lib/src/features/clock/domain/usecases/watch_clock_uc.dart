import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/clock_precision_enum.dart';
import '../repositories/clock_repo.dart';

final class WatchClockUseCase with GDStreamUseCase<ClockPrecision, DateTime> {
  const WatchClockUseCase(this._repository);

  final ClockRepository _repository;

  @override
  Stream<Either<GDException, DateTime>> execute(ClockPrecision input) => _repository.watchNow(input);
}
