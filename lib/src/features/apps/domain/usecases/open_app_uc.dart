import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/installed_app_entity.dart';
import '../repositories/apps_repo.dart';

final class OpenAppUseCase with GDUseCase<InstalledAppEntity, void> {
  const OpenAppUseCase(this._repository);

  final AppsRepository _repository;

  @override
  Future<Either<GDException, void>> execute(InstalledAppEntity input) => _repository.open(input);
}
