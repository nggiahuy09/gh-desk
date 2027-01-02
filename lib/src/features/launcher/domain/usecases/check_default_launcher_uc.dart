import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../repositories/launcher_repo.dart';

final class CheckDefaultLauncherUseCase with GDUseCase<void, bool> {
  const CheckDefaultLauncherUseCase(this._repository);

  final LauncherRepository _repository;

  @override
  Future<Either<GDException, bool>> execute(void input) => _repository.isDefault();
}
