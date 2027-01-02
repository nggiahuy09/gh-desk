import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../repositories/launcher_repo.dart';

final class OpenLauncherSettingsUseCase with GDUseCase<void, void> {
  const OpenLauncherSettingsUseCase(this._repository);

  final LauncherRepository _repository;

  @override
  Future<Either<GDException, void>> execute(void input) => _repository.openSettings();
}
