import 'package:clock/clock.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../repositories/water_repo.dart';

// Logs a glass of the given ml as drunk now; returns the log id.
final class AddWaterUseCase with GDUseCase<int, int> {
  const AddWaterUseCase(this._repository);

  final WaterRepository _repository;

  @override
  Future<Either<GDException, int>> execute(int input) => _repository.add(input, clock.now());
}
