import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/location_entity.dart';
import '../repositories/location_repo.dart';

final class GetLocationUseCase with GDUseCase<void, LocationEntity> {
  const GetLocationUseCase(this._repository);

  final LocationRepository _repository;

  @override
  Future<Either<GDException, LocationEntity>> execute(void input) => _repository.getLocation();
}
