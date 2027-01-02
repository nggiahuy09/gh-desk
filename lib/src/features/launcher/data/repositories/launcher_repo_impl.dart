import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../di/di.dart';
import '../../domain/repositories/launcher_repo.dart';
import '../datasources/launcher_platform_datasrc.dart';

final class LauncherRepositoryImpl extends LauncherRepository with GDRepository {
  final LauncherPlatformDatasource _platform = getIt.get<LauncherPlatformDatasource>();

  @override
  Future<Either<GDException, bool>> isDefault() => guard(_platform.isDefault);

  @override
  Future<Either<GDException, void>> openSettings() => guard(_platform.openSettings);
}
