import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/permission_kind_enum.dart';
import '../entities/permission_status_enum.dart';
import '../repositories/permission_repo.dart';

final class CheckPermissionsUseCase with GDUseCase<Set<PermissionKind>, Map<PermissionKind, PermissionStatus>> {
  const CheckPermissionsUseCase(this._repository);

  final PermissionRepository _repository;

  @override
  Future<Either<GDException, Map<PermissionKind, PermissionStatus>>> execute(Set<PermissionKind> input) => _repository.check(input);
}
