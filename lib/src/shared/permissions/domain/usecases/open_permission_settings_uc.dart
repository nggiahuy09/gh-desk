import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/permission_kind_enum.dart';
import '../repositories/permission_repo.dart';

final class OpenPermissionSettingsUseCase with GDUseCase<PermissionKind, void> {
  const OpenPermissionSettingsUseCase(this._repository);

  final PermissionRepository _repository;

  @override
  Future<Either<GDException, void>> execute(PermissionKind input) => _repository.openSettings(input);
}
