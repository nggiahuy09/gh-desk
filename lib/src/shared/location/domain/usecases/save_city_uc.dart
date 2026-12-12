import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/location_entity.dart';
import '../repositories/location_repo.dart';

final class SaveCityUseCase with GDUseCase<CityLocationEntity, void> {
  const SaveCityUseCase(this._repository);

  final LocationRepository _repository;

  @override
  Future<Either<GDException, void>> execute(CityLocationEntity input) => _repository.saveCity(input);
}
