import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/installed_app_entity.dart';
import '../repositories/apps_repo.dart';

final class GetAppsUseCase with GDUseCase<void, List<InstalledAppEntity>> {
  const GetAppsUseCase(this._repository);

  final AppsRepository _repository;

  @override
  Future<Either<GDException, List<InstalledAppEntity>>> execute(void input) => _repository.getApps();
}
