import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../repositories/location_repo.dart';

final class UseDeviceLocationUseCase with GDUseCase<void, void> {
  const UseDeviceLocationUseCase(this._repository);

  final LocationRepository _repository;

  @override
  Future<Either<GDException, void>> execute(void input) => _repository.useDeviceLocation();
}
