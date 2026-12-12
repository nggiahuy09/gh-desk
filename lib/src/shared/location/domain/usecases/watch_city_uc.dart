import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/location_entity.dart';
import '../repositories/location_repo.dart';

final class WatchCityUseCase with GDStreamUseCase<void, CityLocationEntity?> {
  const WatchCityUseCase(this._repository);

  final LocationRepository _repository;

  @override
  Stream<Either<GDException, CityLocationEntity?>> execute(void input) => _repository.watchCity();
}
