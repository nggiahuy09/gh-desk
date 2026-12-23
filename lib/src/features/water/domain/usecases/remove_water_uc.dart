import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../repositories/water_repo.dart';

// Takes back the glass with the given log id; false when it is already gone.
final class RemoveWaterUseCase with GDUseCase<int, bool> {
  const RemoveWaterUseCase(this._repository);

  final WaterRepository _repository;

  @override
  Future<Either<GDException, bool>> execute(int input) => _repository.remove(input);
}
